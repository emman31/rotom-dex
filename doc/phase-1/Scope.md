# Phase 1 Scope

## Goal

Deliver a useful collection workflow: users can create collections, record their Pokémon status once in shared Pokémon Records, review missing targets, and copy a trade searchstring for those targets.

## Implementation order

1. [Sign in and out](./01-sign-in-and-out.md)
2. [Pokémon Catalog](./02-pokemon-catalog.md)
3. [Update a Pokémon Record](./03-update-a-pokemon-record.md)
4. [Create a Collection](./04-create-a-collection.md)
5. [Browse Collection Targets](./05-browse-collection-targets.md)
6. [Bulk Update Pokémon Records](./06-bulk-update-pokemon-records.md)
7. [Review Missing Entries](./07-review-missing-entries.md)
8. [Generate and Copy a Trade Searchstring](./08-generate-and-copy-searchstring.md)

## In scope

- Use a shared Pokémon reference catalog with distinct entries for supported species and forms, explicit evolution relationships, and standard/shiny collectible variants.
- Create a collection from a supported predefined model or as a custom collection.
- Browse a collection's targets and show each target's progress from the user's shared Pokémon Record.
- Track Pokédex registration and storage independently on each user's Pokémon Record, whether or not a collection currently targets it.
- Update one Pokémon Record at a time.
- Select multiple catalog-entry/variant pairs in the frontend and update their records through the explicit bulk-record route.
- Review a collection's missing targets, derived from its requirements and the user's shared records.
- Generate and copy a trade searchstring representing those missing targets.
- Authenticate users and restrict access to their collections and Pokémon Records.

## Requirements across stories

- Collection definitions, target sets, and requirements use regular CRUD; they are not event-sourced.
- Every accepted Pokémon Record progress change is persisted as a domain event and reflected in a rebuildable record read model.
- Record events use the stable user, catalog-entry, and collectible-variant identifiers, not display names.
- Registration and storage are independent facts on a shared Pokémon Record. Collections read that record and derive missing status from their own requirements.
- Individual record updates use record-version concurrency. A bulk update checks each submitted record version independently, applies non-conflicting updates, and reports stale records without changing them; one conflict must not block other updates.
- Users can access only their own collections and Pokémon Records.

## Out of scope

- Importing Pokémon Records or collections from searchstrings, spreadsheets, or other formats.
- Import conflict resolution.
- User-facing record change history or undo.
- Account synchronization across devices.
- A distributed event bus or a separate event-store service.
- Snapshots unless replay performance demonstrates a need.

## Success criterion

A user can create or select a collection, distinguish its Pokémon forms and standard/shiny targets, record progress individually or for an explicit bulk selection, verify which targets are missing, and copy an accurate searchstring for them.

## Decisions to make before implementation

- How users obtain accounts: self-registration or provisioned accounts.
- Which Pokémon and forms the initial catalog and predefined models support.
- Which predefined collection models are available initially.
- The exact searchstring format supported by the first release.
- Whether that searchstring format can represent shiny variants.
