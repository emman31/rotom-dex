# Generate and Copy a Trade Searchstring

## User story

As a user, I can generate and copy a searchstring for my missing collection targets so I can use it when trading.

## Acceptance criteria

- The searchstring represents the missing targets in a collection the user owns, derived from its requirements and the user's shared Pokémon Records, including catalog form and collectible variant where supported by the agreed format.
- The output follows the format supported by the first release.
- If the agreed format cannot represent a missing target variant, the limitation is made clear rather than silently omitting it.
- The user can copy the generated searchstring and receives confirmation that it was copied.
- If there are no missing targets, the user sees an appropriate empty state instead of an invalid searchstring.
- Generating a searchstring does not change the collection or Pokémon Records and does not append domain events.
