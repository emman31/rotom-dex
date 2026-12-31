# Pokémon Catalog

## User story

As a collector, I can select a specific Pokémon form and collectible variant from a shared catalog so my collections refer to the correct entries.

## Acceptance criteria

- The catalog has a stable, unique identifier for each supported species/form entry. Display names and Pokédex numbers are not used as identity.
- Regional and special forms are distinct entries. For example, Kanto, Alolan, and Galarian Meowth are separate entries.
- Evolution relationships are explicit and form-specific. For example, Galarian Meowth links to Perrserker rather than an evolution inferred from the species name.
- Each supported entry can be selected as a standard or shiny collectible variant.
- Collection targets and Pokémon Record events refer to the stable catalog entry identifier and collectible variant, not display labels.
- Catalog data is maintained as regular reference data, not through event sourcing.
