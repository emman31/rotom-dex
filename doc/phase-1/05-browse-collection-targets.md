# Browse Collection Targets

## User story

As a user, I can browse the targets in a collection and see each one's progress from my shared Pokémon Records.

## Acceptance criteria

- The user can browse entries in a collection they own.
- Each target identifies its catalog entry and standard or shiny collectible variant.
- Pokédex registration and storage are read from the user's Pokémon Record for the same catalog-entry/variant pair and are shown independently, so both can be true.
- The same Pokémon Record status is shown in every collection that includes that pair.
- The collection shows a target as missing when its requirements are not satisfied by the shared record.
- Record progress is exposed through a read model rebuildable from Pokémon Record events; collection targets and requirements remain regular collection data.
