# Public API

## Status

This document proposes the frontend-facing HTTP API for the phase-one workflows. It is a contract for implementation, not a description of routes that are already available. The current backend API route only exposes `/diag`.

The API is for the Rotom Dex frontend and its authenticated users; it is not an unauthenticated public catalog service. Collection data and Pokémon Records are private to their owner.

Examples use illustrative IDs, counts, hosts, tokens, and searchstring values; they do not imply that a specific catalog entry or collection model is supported.

## Conventions

- Base path: `/api/v1`
- Request and response bodies use JSON (`Content-Type: application/json`).
- IDs are opaque stable strings. Pokémon catalog entry IDs, rather than names or Pokédex numbers, identify forms.
- `variant` is `standard` or `shiny`. A collection target is identified by its catalog entry and variant.
- List endpoints return `{ "data": [...], "meta": { ... } }`. Lists that can grow use cursor pagination: `?cursor=...&perPage=50`; the response metadata contains `nextCursor` (or `null`).
- A successful read returns `200`; creation returns `201`; a successful single-record update or sign-out returns `204`. Bulk record updates return `200` with their result.
- Collection resources include a monotonically increasing `version` and expose it as an `ETag`, for example `ETag: "12"`. Collection mutations require the current value through `If-Match`; a stale version returns `409 Conflict`.
- A Pokémon Record exposes its current version as an `ETag`. A record with no progress events is an empty record with version `0`. Record updates require the current `ETag` through `If-Match` and return the updated value in `ETag`; a stale version returns `409 Conflict`.
- Authentication uses an application session. If the frontend uses cookie-based sessions, it must send credentials and follow the backend's CSRF requirements for state-changing requests. Exact cookie and CSRF setup is an implementation detail.

## Authentication

Users can sign in with Google or with a Rotom Dex username and password. Both methods establish the same Rotom Dex application session and provide access to the same user profile and owned collections. Rotom Dex remains responsible for user records, collection ownership, and authorization. Google identity is associated with a local user using Google's stable subject (`sub`), not email alone.

| Method | Path | Purpose |
| --- | --- | --- |
| `GET` | `/auth/google/redirect` | Start Google sign-in in the browser |
| `GET` | `/auth/google/callback` | Handle Google's callback and establish the application session |
| `POST` | `/auth/session` | Sign in with a Rotom Dex username and password |
| `DELETE` | `/auth/session` | Sign out and invalidate the current session |
| `GET` | `/me` | Get the signed-in user's public profile |

### Google sign-in

The frontend starts sign-in by navigating the browser to `/auth/google/redirect`. The backend redirects the browser to Google, validates the callback and OAuth state, establishes the Rotom Dex session, then redirects to a configured frontend location. Provider tokens are not exposed in frontend URLs or used as the frontend's ongoing Rotom Dex session.

Example redirect request and response:

```text
GET /api/v1/auth/google/redirect HTTP/1.1
Host: api.example

HTTP/1.1 302 Found
Location: https://accounts.google.com/o/oauth2/v2/auth?...
```

The `code` and `state` values are illustrative callback parameters, not values the frontend should construct or persist. If sign-in is denied or fails, the backend redirects to the configured frontend with a safe error indication and no provider tokens.

Example callback request from Google and backend response:

```text
GET /api/v1/auth/google/callback?code=example-code&state=example-state HTTP/1.1
Host: api.example

HTTP/1.1 302 Found
Location: https://app.example/auth/complete
Set-Cookie: rotom_session=<opaque>; HttpOnly; Secure; SameSite=Lax
```

### Username/password sign-in

Example sign-in request and response:

```http
POST /api/v1/auth/session HTTP/1.1
Content-Type: application/json

{
  "username": "collector",
  "password": "..."
}

HTTP/1.1 200 OK
Set-Cookie: rotom_session=<opaque>; HttpOnly; Secure; SameSite=Lax
Content-Type: application/json

{
  "id": "user-123",
  "username": "collector"
}
```

On success, the backend establishes a Rotom Dex application session and returns the user's public profile. Invalid credentials return `401` with a safe, user-presentable message; they must not disclose whether an account exists.

### Shared session

`GET /me` returns the signed-in user's public profile or `401` when there is no valid application session. `DELETE /auth/session` invalidates the current session regardless of how the user signed in. If both sign-in methods are available, do not automatically link accounts solely because their email addresses match; account linking, if supported, must be an explicit authenticated flow.

Example `GET /me` request and response:

```http
GET /api/v1/me HTTP/1.1

HTTP/1.1 200 OK
Content-Type: application/json

{
  "id": "user-123",
  "username": "collector"
}
```

Example sign-out request and response:

```http
DELETE /api/v1/auth/session HTTP/1.1
Cookie: rotom_session=<opaque>

HTTP/1.1 204 No Content
Set-Cookie: rotom_session=; Max-Age=0; HttpOnly; Secure; SameSite=Lax
```

## Pokémon catalog

| Method | Path | Purpose |
| --- | --- | --- |
| `GET` | `/catalog/entries` | Browse catalog entries |
| `GET` | `/catalog/entries/{entryId}` | Read one entry and its explicit evolution links |

`GET /catalog/entries` supports cursor pagination and optional filters for supported catalog metadata, including text search, region/form, and evolution relationships as they become available. The response exposes stable IDs, display data, and supported metadata; clients must not synthesize IDs from names or numbers.

Example catalog list request and response:

```http
GET /api/v1/catalog/entries?region=alola&perPage=50 HTTP/1.1

HTTP/1.1 200 OK
Content-Type: application/json

{
  "data": [
    {
      "id": "meowth-alola",
      "name": "Meowth",
      "form": "Alolan",
      "region": "Alola",
      "pokedexNumber": 52,
      "evolvesTo": ["persian-alola"],
      "variants": ["standard", "shiny"]
    }
  ],
  "meta": {
    "nextCursor": null
  }
}
```

Example single-entry request and response:

```http
GET /api/v1/catalog/entries/meowth-alola HTTP/1.1

HTTP/1.1 200 OK
Content-Type: application/json

{
  "id": "meowth-alola",
  "name": "Meowth",
  "form": "Alolan",
  "region": "Alola",
  "pokedexNumber": 52,
  "evolvesTo": ["persian-alola"],
  "variants": ["standard", "shiny"]
}
```

The exact catalog metadata and filter vocabulary depend on the catalog data maintained by the backend.

## Pokémon Records

Pokémon Records belong to the signed-in user and are independent of collections. A record is identified by a catalog entry and collectible variant; its registration and storage facts are shared by every collection that targets the same pair.

| Method | Path | Purpose |
| --- | --- | --- |
| `GET` | `/pokemon-records` | Browse the user's recorded Pokémon Records |
| `GET` | `/pokemon-records/{catalogEntryId}/{variant}` | Read one record, including its current version |
| `PATCH` | `/pokemon-records/{catalogEntryId}/{variant}` | Set or clear one or both progress facts |
| `PATCH` | `/pokemon-records/bulk` | Update an explicit set of Pokémon Records |

`GET /pokemon-records` is cursor-paginated and returns records with at least one recorded progress event. Each list item includes its current `version`; the individual record endpoint exposes that version as an `ETag`. The individual endpoint returns the logical record even when it has no events; in that case both facts are `false` and the `ETag` is `"0"`.

Example records list request and response:

```http
GET /api/v1/pokemon-records?perPage=50 HTTP/1.1

HTTP/1.1 200 OK
Content-Type: application/json

{
  "data": [
    {
      "catalogEntryId": "meowth-alola",
      "variant": "standard",
      "registered": true,
      "inStorage": false,
      "version": 5
    }
  ],
  "meta": {
    "nextCursor": null
  }
}
```

Example single-record request and response:

```http
GET /api/v1/pokemon-records/meowth-alola/standard HTTP/1.1

HTTP/1.1 200 OK
ETag: "5"
Content-Type: application/json

{
  "catalogEntryId": "meowth-alola",
  "variant": "standard",
  "registered": true,
  "inStorage": false
}
```

Individual update request:

```http
PATCH /api/v1/pokemon-records/meowth-alola/standard HTTP/1.1
If-Match: "5"
Content-Type: application/json

{
  "inStorage": true
}

HTTP/1.1 204 No Content
ETag: "6"
```

Only provided properties change; each must be a boolean. Registration and storage remain independent. Send the record's current `ETag` in `If-Match`. A successful update returns `204` with the updated record version in `ETag`. Accepted changes append record domain events; the client does not submit event names or event payloads.

### Bulk progress updates

Bulk updates are user-scoped and are not limited to targets in a collection. The frontend selects the catalog-entry/variant pairs to update, using catalog metadata such as region, then submits those exact records and their current versions to `/pokemon-records/bulk`. The route accepts explicit records only; it does not accept a catalog filter.

Each explicit update identifies one catalog-entry/variant pair, provides its current `expectedVersion`, and sets one or both independent progress facts. A record with no progress events has version `0`.

Example explicit bulk request and response:

```http
PATCH /api/v1/pokemon-records/bulk HTTP/1.1
Content-Type: application/json

{
  "updates": [
    {
      "catalogEntryId": "meowth-alola",
      "variant": "standard",
      "expectedVersion": 5,
      "progress": { "inStorage": true }
    },
    {
      "catalogEntryId": "meowth-alola",
      "variant": "shiny",
      "expectedVersion": 0,
      "progress": { "registered": true }
    }
  ]
}

HTTP/1.1 200 OK
Content-Type: application/json

{
  "updated": [
    {
      "catalogEntryId": "meowth-alola",
      "variant": "standard",
      "registered": true,
      "inStorage": true,
      "version": 6
    }
  ],
  "conflicts": [
    {
      "catalogEntryId": "meowth-alola",
      "variant": "shiny",
      "expectedVersion": 0,
      "currentVersion": 2
    }
  ]
}
```

The server validates each expected version independently. Records with matching versions are updated; stale records are listed in `conflicts` with their current version and are not changed. The request returns `200` even when some or all records conflict, so one stale record does not block updates to the others. Events for each accepted record are appended atomically. Each update must include at least one progress property; duplicate catalog-entry/variant pairs in one request are invalid.

## Collection models and collections

| Method | Path | Purpose |
| --- | --- | --- |
| `GET` | `/collection-models` | List available predefined collection models |
| `GET` | `/collections` | List the signed-in user's collections |
| `POST` | `/collections` | Create a custom collection or one from a model |
| `GET` | `/collections/{collectionId}` | Read collection metadata and current version |

Example collection-model list request and response:

```http
GET /api/v1/collection-models HTTP/1.1

HTTP/1.1 200 OK
Content-Type: application/json

{
  "data": [
    {
      "id": "example-living-model",
      "name": "Example Living Collection Model",
      "targetCount": 2,
      "requirements": {
        "registered": false,
        "inStorage": true
      }
    }
  ],
  "meta": {
    "nextCursor": null
  }
}
```

Example collection list request and response:

```http
GET /api/v1/collections HTTP/1.1

HTTP/1.1 200 OK
Content-Type: application/json

{
  "data": [
    {
      "id": "collection-123",
      "name": "My collection",
      "version": 1,
      "targetCount": 2,
      "requirements": {
        "registered": false,
        "inStorage": true
      }
    }
  ],
  "meta": {
    "nextCursor": null
  }
}
```

A create request selects exactly one source: a predefined model or a custom definition.

Example create-from-model request and response:

```http
POST /api/v1/collections HTTP/1.1
Content-Type: application/json

{
  "name": "My collection",
  "modelId": "example-living-model"
}

HTTP/1.1 201 Created
Location: /api/v1/collections/collection-123
ETag: "1"
Content-Type: application/json

{
  "id": "collection-123",
  "name": "My collection",
  "version": 1,
  "requirements": {
    "registered": false,
    "inStorage": true
  },
  "targetCount": 2
}
```

Example custom collection request:

```http
POST /api/v1/collections HTTP/1.1
Content-Type: application/json

{
  "name": "My custom collection",
  "custom": {
    "requirements": {
      "registered": true,
      "inStorage": true
    },
    "targets": [
      { "catalogEntryId": "meowth-alola", "variant": "standard" },
      { "catalogEntryId": "meowth-alola", "variant": "shiny" }
    ]
  }
}
```

Example custom-collection response:

```http
HTTP/1.1 201 Created
Location: /api/v1/collections/collection-456
ETag: "1"
Content-Type: application/json

{
  "id": "collection-456",
  "name": "My custom collection",
  "version": 1,
  "requirements": {
    "registered": true,
    "inStorage": true
  },
  "targetCount": 2
}
```

For a custom collection, the `requirements` apply to each target in that definition. A predefined model supplies its own target set and requirements. The response includes the created collection ID, version, requirements, and target count. The model list describes the supported models and their target/requirement summaries so the frontend can present a selection before creating a collection.

Example collection detail request and response:

```http
GET /api/v1/collections/collection-123 HTTP/1.1

HTTP/1.1 200 OK
ETag: "1"
Content-Type: application/json

{
  "id": "collection-123",
  "name": "My collection",
  "version": 1,
  "requirements": {
    "registered": false,
    "inStorage": true
  },
  "targetCount": 2
}
```

## Browsing collection targets

| Method | Path | Purpose |
| --- | --- | --- |
| `GET` | `/collections/{collectionId}/targets` | Browse targets and progress |
| `GET` | `/collections/{collectionId}/missing` | Browse targets missing one or more required facts |

The targets endpoint supports cursor pagination and filters for catalog entry, variant, region/form, registration, storage, and missing status where the corresponding catalog metadata exists.

Example targets request and response:

```http
GET /api/v1/collections/collection-123/targets?perPage=50 HTTP/1.1

HTTP/1.1 200 OK
Content-Type: application/json

{
  "data": [
    {
      "catalogEntryId": "meowth-alola",
      "variant": "standard",
      "registered": true,
      "inStorage": false,
      "required": {
        "registered": false,
        "inStorage": true
      },
      "missing": true
    },
    {
      "catalogEntryId": "meowth-alola",
      "variant": "shiny",
      "registered": false,
      "inStorage": false,
      "required": {
        "registered": false,
        "inStorage": true
      },
      "missing": true
    }
  ],
  "meta": {
    "nextCursor": null
  }
}
```

`registered` and `inStorage` come from the user's shared Pokémon Record for the same catalog entry and variant. If that record has no progress events, both values are `false`. `missing` is derived by the backend from the target's requirements and shared record; clients should display it, not write it. The missing endpoint uses the same target representation and is empty when every target is complete.

Example missing-targets request and response:

```http
GET /api/v1/collections/collection-123/missing?perPage=50 HTTP/1.1

HTTP/1.1 200 OK
Content-Type: application/json

{
  "data": [
    {
      "catalogEntryId": "meowth-alola",
      "variant": "standard",
      "registered": true,
      "inStorage": false,
      "required": {
        "registered": false,
        "inStorage": true
      },
      "missing": true
    },
    {
      "catalogEntryId": "meowth-alola",
      "variant": "shiny",
      "registered": false,
      "inStorage": false,
      "required": {
        "registered": false,
        "inStorage": true
      },
      "missing": true
    }
  ],
  "meta": {
    "nextCursor": null
  }
}
```

## Trade searchstring

| Method | Path | Purpose |
| --- | --- | --- |
| `GET` | `/collections/{collectionId}/trade-searchstring` | Generate a searchstring for missing targets |

Example request and response:

```http
GET /api/v1/collections/collection-123/trade-searchstring HTTP/1.1

HTTP/1.1 200 OK
Content-Type: application/json

{
  "searchstring": "generated-format-string",
  "targetCount": 2,
  "unsupportedTargets": []
}
```

The backend generates the string from the current missing targets; this read does not mutate the collection or append events. If no targets are missing, return `searchstring: null` and `targetCount: 0`. If the agreed format cannot represent a missing target (including a shiny variant if unsupported), include that target in `unsupportedTargets` rather than silently omitting it. The exact string syntax remains subject to the phase-one searchstring-format decision.

## Errors

Errors use a consistent JSON envelope:

```json
{
  "error": {
    "code": "validation_failed",
    "message": "The request could not be completed.",
    "fields": {
      "name": ["A collection name is required."]
    }
  }
}
```

Expected status codes:

| Status | Meaning |
| --- | --- |
| `400` | Malformed request |
| `401` | Missing/invalid authentication or invalid credentials |
| `403` | Authenticated but not permitted |
| `404` | Resource not found; an inaccessible collection or Pokémon Record may also be reported as not found to avoid revealing another user's data |
| `409` | Stale version on a single-resource update or another state conflict; bulk record conflicts are reported per record in a `200` response |
| `422` | Valid JSON that fails field or domain validation |
| `429` | Rate limit exceeded |

Validation errors should identify invalid fields where practical. Do not return stack traces, credentials, or another user's collection data.

## Frontend workflow

1. Sign in, then load `/me`.
2. Load `/collection-models` and `/collections`; create a collection if needed.
3. Browse `/catalog/entries` to support target selection, and `/collections/{id}/targets` to render collection requirements alongside shared record progress.
4. Send individual progress changes to `/pokemon-records/{catalogEntryId}/{variant}` using the current record `ETag`; select any bulk set in the frontend and submit its records and current versions to `/pokemon-records/bulk`.
5. Read `/collections/{id}/missing` and `/collections/{id}/trade-searchstring` to support the missing-target and trade workflows.
6. Sign out when requested.

## Not included in phase one

This contract does not define collection import, conflict resolution, user-facing event history, undo, cross-device synchronization, or general catalog editing. Those capabilities are out of scope in the phase-one scope document.
