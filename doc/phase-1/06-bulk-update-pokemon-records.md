# Bulk Update Pokémon Records

## User story

As a user, I can select multiple catalog-entry/variant pairs and update them in one request, even if some selected records have changed since I last read them.

## Acceptance criteria

- The frontend can select catalog entries by a supported shared characteristic, such as region, and choose standard or shiny variants.
- The frontend shows the exact catalog-entry/variant pairs selected before submitting the update; there is no server-side preview route.
- The submitted request uses `PATCH /pokemon-records/bulk` and includes each selected pair, its current record version, and the progress facts to set or clear.
- Records can be updated even when no collection currently targets them.
- Registration and storage remain independent; only the submitted facts on the selected records change.
- Accepted changes append Pokémon Record domain events, and every collection targeting an updated pair reflects its shared record status.
- The server checks each submitted record version independently, updates records whose versions match, and reports stale records as conflicts without changing them.
- A conflict on one record does not block updates to other records in the same request; the response reports updated records and conflicts separately.
- Rebuilding the record read model from events reproduces the bulk update.
