# Technical

## Architecture Decision

Rotom Dex will use event sourcing for user Pokémon Record progress only.

Event sourcing is not required for authentication, the Pokémon catalog, collection definitions, or general application CRUD. Those areas will use normal database models and transactions.

Each meaningful change to a user's Pokémon Records will be represented by immutable domain events. Record read models will be derived from the event history. Collection targets and requirements remain regular collection data; collection progress and missing targets are derived by combining that data with the user's shared record read model.

## Laravel Package

Use [Spatie Laravel Event Sourcing](https://spatie.be/docs/laravel-event-sourcing/v7/introduction) for Pokémon Record event sourcing.

It provides event storage, aggregates, projectors, event replay, and snapshots for record events and their read models. It is not used for authentication, the Pokémon catalog, collection definitions, or unrelated CRUD.

## Scope

Event-sourced Pokémon Record changes include:

- Recording or clearing Pokédex registration
- Recording or clearing storage
- Bulk progress updates across selected records
- Progress changes resulting from imports, when imports are supported
- Corrections and undo actions represented as new events

Regular CRUD is suitable for:

- Users and authentication
- The reference Pokémon catalog
- Regional and special-form metadata
- Collection definitions, target sets, and requirements
- Authentication sessions
- Temporary UI state
- Page visits and searchstring copy activity

Collection creation, metadata changes, and target edits do not append record events. They change collection data and do not change the user's Pokémon Records.

## Pokémon Catalog

The Pokémon catalog is reference data managed with regular database models and transactions, not event sourcing.

Each supported species/form combination has a stable catalog entry identifier. Regional and special forms are separate entries grouped under their base species; display names and Pokédex numbers are attributes, not identity keys. Evolution relationships are explicit links between catalog entries so regional evolution lines resolve correctly.

Standard and shiny are collectible variants of a catalog entry, not separate species or forms. A user's Pokémon Record is identified by its user, catalog entry, and collectible variant. Events must store these stable identifiers rather than display names.

## Pokémon Records and Collection Progress

Pokédex registration and storage are independent facts on a user's Pokémon Record. A record may be both registered and in storage. The same record is shared by every collection owned by that user that targets the same catalog entry and collectible variant.

A collection defines which facts are required for each of its targets. A target is missing when the shared Pokémon Record does not satisfy one or more of those requirements. Missing is derived from collection data and record progress; it is not an independently recorded fact.

## Domain Events

The initial event set should include:

- `PokemonMarkedRegistered`
- `PokemonMarkedUnregistered`
- `PokemonMarkedInStorage`
- `PokemonRemovedFromStorage`

Events should describe user intent instead of database operations. For example, use `PokemonMarkedInStorage` rather than `PokemonRecordUpdated`.

Each event should contain enough data to be replayed independently:

- Pokémon Record aggregate identifier
- Aggregate or record version
- Timestamp
- User identifier that owns the record
- Actor identifier
- Stable catalog entry and collectible variant identifiers
- Event-specific progress data
- Import identifier or source where applicable

Collection identifiers and collection requirements do not belong in record progress events: a record change can affect several collections, and collection requirements are maintained with the collection definition.

## Aggregate and State Model

Each Pokémon Record is an aggregate identified by the user, catalog entry, and collectible variant. The aggregate enforces record rules and decides whether a command can produce events.

Commands, such as `MarkPokemonInStorage`, load the relevant record events, validate the command against reconstructed record state, and append the resulting event. Registration and storage commands update independent facts. The record aggregate is the consistency boundary for progress changes.

Collections are not event-sourced aggregates. Their targets and requirements are stored as regular collection data. Collection views combine that data with the Pokémon Record read model to show progress and derive missing targets. A record update is visible to every collection that includes its catalog entry and variant.

## Projections

The current Pokémon Record state will be exposed through database projections rebuilt from record events.

Initial projections should support:

- Pokémon Records for a user
- Registered Pokémon
- Pokémon in storage
- Record change history, if exposed

Collection views should combine collection definitions with the record projection to support:

- Targets and their shared progress
- Missing targets, derived from collection requirements
- Collection membership by region or form
- Collection membership by standard or shiny variant
- Trade searchstring generation

If a record projection is corrupted or its rules change, it should be rebuilt from the record event streams. Collection views must also reflect current collection definitions, which are maintained separately from the event streams.

## Import Behavior

An import is a collection of intentions, not one database update.

When imports are supported, an import should resolve its input and any conflicts into events for the affected Pokémon Records. Import identifiers and source details may be included as event metadata. Failed attempts that do not change a record are not record progress events.

Bulk updates should result in record events rather than a separate mutable update log.

## Consistency

Individual record commands should use optimistic concurrency control. The Pokémon Record version should prevent two concurrent updates to the same record from silently overwriting each other. Collection versioning does not protect shared record progress.

A bulk operation should identify its exact set of affected records and validate each record's expected version independently. Append events for records whose versions match and report stale records as conflicts without changing them; one conflict must not block unrelated valid updates. Event appends remain atomic per record, but the batch as a whole is not all-or-nothing.

The event append and the updated record projection do not need to be immediately identical if projections are processed asynchronously, but they must be consistent and rebuildable. For MVP-critical reads, a synchronous projection or rebuildable read table is acceptable.

## Storage

The event store should be append-only. Events should not be updated or deleted for normal application behavior.

An event-store table should include at least:

- Event ID
- Aggregate type
- Aggregate ID
- Aggregate version
- Event type
- Event payload
- Metadata
- Timestamp

Do not store sensitive UI or temporary state in the event store.

## Event Evolution

Event payloads should use explicit versions or a stable schema where practical.

When an event format changes:

- Existing events should remain readable.
- New events should use a new event version or an explicit upcasting strategy.
- Replay and projection rebuilds should be tested against stored event fixtures.

## Privacy and Retention

Record event history is durable personal data. Deleting a collection does not delete shared Pokémon Records, because those records may be used by other collections. Deleting a user or their Pokémon Records must remain consistent with retention and deletion requirements.

Before exposing record history in the UI or adding account synchronization, document the supported retention and deletion behavior.

## Pros

- Keeps a complete history of meaningful changes to a user's Pokémon Records.
- Makes record imports replayable and their results easier to diagnose.
- Allows undo, correction, and future record change-history features.
- Models progress independently of any one collection.
- Supports rebuilding collection progress, missing-target, and searchstring views from shared record state.
- Provides a useful learning environment for event sourcing without applying it to every system.

## Cons

- Adds complexity compared with record CRUD.
- Requires event versioning and projection rebuild tooling.
- Requires concurrency and conflict handling for bulk updates and simultaneous changes.
- Makes deleted or sensitive personal data subject to history-retention requirements.
- Can become noisy if implementation-level or temporary UI actions are stored as events.
- Requires more testing to verify replay, projections, and aggregate behavior.

## MVP Boundary

The initial implementation should use Pokémon Record events and rebuildable record read models, but should avoid introducing a distributed event bus or a separate event-store service.

Store events in the existing database, process projections synchronously or with a simple application-level projection worker, and add snapshots only if event replay becomes a measured performance problem.
