# Create a Collection

## User story

As a user, I can create a custom collection or choose a supported predefined model so I can define the Pokémon targets and progress requirements I want to track.

## Acceptance criteria

- The user can create a custom collection or select an available predefined model.
- The new collection belongs to the signed-in user.
- A user can access and change only their own collections.
- The collection defines whether its targets require Pokédex registration, storage, or both.
- Its targets identify catalog entries and standard or shiny variants; a predefined model initializes the targets it supports.
- Collection definitions, target sets, and requirements are stored as regular collection data, not as Pokémon Record events.
- Creating or changing a collection does not create, clear, or otherwise change the user's Pokémon Records.
- The created collection is available to its owner, and its initial targets and requirements match the selected model or custom definition.
