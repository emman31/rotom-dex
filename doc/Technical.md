# Technical

## Architecture Decision

Rotom Dex will use event sourcing for collection management only.

Event sourcing is not required for authentication, the Pokémon catalog, or general application CRUD. Those areas will use normal database models and transactions.

Collection state and every meaningful change to that state will be represented by immutable domain events. Read models, such as current membership and missing Pokémon, will be derived from the event history.

## Laravel Package

Use [Spatie Laravel Event Sourcing](https://spatie.be/docs/laravel-event-sourcing/v7/introduction) for event sourcing in collection management.

It provides event storage, aggregates, projectors, event replay, and snapshots for collection events and their read models. It is not used for authentication, the Pokémon catalog, or unrelated CRUD.

## Scope

Event-sourced collection management includes:

- Collection creation and metadata changes
- Pokémon state changes
- Bulk regional updates
- Collection imports
- Import completion and conflict resolution
- Removing or correcting collection entries
- Undo and correction actions

Regular CRUD is suitable for:

- Users and authentication
- The reference Pokémon catalog
- Regional and special-form metadata
- Authentication sessions
- Temporary UI state
- Page visits and searchstring copy activity

## Domain Events

The initial event set should include:

- `CollectionCreated`
- `CollectionMetadataChanged`
- `PokemonMarkedRegistered`
- `PokemonMarkedInStorage`
- `PokemonMarkedMissing`
- `PokemonEntryRemoved`
- `CollectionEntriesImported`
- `CollectionImportFailed`
- `CollectionImportConflictResolved`

Events should describe user intent instead of database operations. For example, use `PokemonMarkedInStorage` rather than `CollectionRowUpdated`.

Each event should contain enough data to be replayed independently:

- Collection identifier
- Aggregate or collection version
- Timestamp
- Actor identifier
- Event-specific Pokémon and form identifiers
- Import identifier or source where applicable

## Aggregate and State Model

Each collection is an aggregate identified by a collection ID. A collection aggregate will enforce domain rules and decide whether a command can produce events.

Commands, such as `MarkPokemonInStorage` or `ImportCollectionEntries`, will load the collection's relevant events, validate the command against reconstructed state, and append the resulting events.

The aggregate is not the UI-facing read model. It is the consistency boundary for collection changes.

## Projections

Current collection state will be exposed through database projections rebuilt from events.

Initial projections should support:

- Pokémon currently in a collection
- Registered Pokémon
- Pokémon in storage
- Missing Pokémon
- Collection membership by region or form
- Trade searchstring generation
- Collection change history

If a projection is corrupted or its rules change, it should be rebuilt from the event stream.

## Import Behavior

An import is a collection of intentions, not one database update.

An import should append events for the import's outcome and for the resulting collection changes. Existing values and conflicts should be resolved explicitly so that replay and future reporting remain deterministic.

Bulk updates should result in domain events rather than a separate mutable update log.

## Consistency

Collection commands should use optimistic concurrency control. The collection version should prevent two concurrent updates from silently overwriting each other.

The event append and the updated projection do not need to be immediately identical if projections are processed asynchronously, but they must be consistent and rebuildable. For MVP-critical reads, a synchronous projection or rebuildable read table is acceptable.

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

Event history is durable personal data. A deleted collection or Pokémon entry should remain consistent with retention and deletion requirements.

Before exposing history in the UI or adding account synchronization, document the supported retention and deletion behavior.

## Pros

- Keeps a complete history of meaningful collection changes.
- Makes imports replayable and their results easier to diagnose.
- Allows undo, correction, and future change-history features.
- Models collection behavior with explicit domain language.
- Supports rebuilding missing-Pokémon and searchstring views from the event history.
- Provides a useful learning environment for event sourcing without applying it to every system.

## Cons

- Adds complexity compared with collection CRUD.
- Requires event versioning and projection rebuild tooling.
- Requires concurrency and conflict handling for imports and simultaneous updates.
- Makes deleted or sensitive personal data subject to history-retention requirements.
- Can become noisy if implementation-level or temporary UI actions are stored as events.
- Requires more testing to verify replay, projections, and aggregate behavior.

## MVP Boundary

The initial implementation should use collection events and rebuildable read models, but should avoid introducing a distributed event bus or a separate event-store service.

Store events in the existing database, process projections synchronously or with a simple application-level projection worker, and add snapshots only if event replay becomes a measured performance problem.
