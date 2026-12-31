# Update a Pokémon Record

## User story

As a user, I can record or clear the registration and storage status for a specific catalog entry and variant so every collection that targets it can use the same progress.

## Acceptance criteria

- The user can record or clear Pokédex registration and storage independently on their Pokémon Record for a catalog entry and standard or shiny variant.
- A user can access and update only their own Pokémon Records.
- Each accepted change is persisted as a domain event, such as `PokemonMarkedRegistered`, `PokemonMarkedUnregistered`, `PokemonMarkedInStorage`, or `PokemonRemovedFromStorage`, using the stable catalog entry identifier and collectible variant.
- A stale record version is reported as a conflict rather than silently overwriting another change.
- Rebuilding the record read model from events reproduces the updated status.
