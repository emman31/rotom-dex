# Lexicon

## Species

A species is a base Pokémon type, such as Meowth or Eevee.

## Form

A form is a supported presentation or variant of a Pokémon species. Regional forms, Mega Evolutions, Dynamax forms, and Gigantamax forms are represented as distinct catalog entries.

## Catalog

The catalog is the shared reference of Pokémon species and form entries available to users. It is maintained independently of collections.

## Catalog Entry

A catalog entry is one supported species/form combination. It has a stable, opaque identifier that does not depend on a display name or Pokédex number.

Regional and special forms are separate catalog entries, even when they share the same base species. Display names and Pokédex numbers describe entries but do not identify them.

## Evolution Relationship

An evolution relationship is an explicit link between catalog entries. It identifies the forms that evolve into or from each other, so regional evolution lines remain distinct.

## Collectible Variant

A collectible variant is a selectable condition of a catalog entry. The supported variants are standard and shiny. A variant belongs to a catalog entry; it does not create a separate species or form.

## Pokémon Record

A Pokémon Record is one user's recorded status for one catalog entry and collectible variant. It records whether that target is registered in the user's Pokédex and whether it is in storage.

The record is shared across the user's collections. If multiple collections include the same catalog entry and variant, they use the same record to determine progress. A record represents status, not an individual Pokémon specimen or a count of specimens.

## Pokémon Records

Pokémon Records are the set of catalog-entry and collectible-variant statuses recorded for one user. A user can have a record even when no collection currently targets that entry and variant.

## Progress Fact

A progress fact is an independently recorded status on a Pokémon Record:

- **Pokédex registration**: the target is registered in the user's Pokédex.
- **Storage**: the target is in the user's storage.

A record may have both facts, only one fact, or neither. Recording or clearing one fact does not imply any change to the other.

## Record Progress (Action)

Record progress means recording or clearing one or more progress facts on a user's Pokémon Records. For a single target, the update applies to the record for that catalog entry and collectible variant.

## Collection

A collection is a user's goal or plan for one or more Pokémon catalog entries and collectible variants. It may represent an entire Pokédex or a subset, such as Kanto, Mega Evolutions, Dynamax Pokémon, or a custom combination.

A collection is an instance owned by a user. It defines its target set and the progress requirements for those targets. It refers to Pokémon Records to determine progress; it does not keep a separate copy of the user's status.

## Collection Model

A collection model is a reusable definition that supplies a collection's name, target set, and requirements. A predefined model is maintained by the application, while a custom collection is defined by the user.

Examples of predefined models include a Full Pokédex Collection, Full Living Collection, Mega Collection, Dynamax Collection, and Gigantamax Collection.

## Predefined Collection

A predefined collection is a collection created from a supported collection model. The model supplies its target set and requirements before the user uses or updates the collection.

## Custom Collection

A custom collection is a collection defined by a user from selected catalog entries and variants. It has user-selected targets and requirements.

## Collection Target

A collection target is a catalog entry plus one collectible variant selected by a collection. For example, standard Alolan Meowth and shiny Alolan Meowth are separate targets.

A target identifies what the collection tracks; its progress comes from the user's Pokémon Record for the same catalog entry and variant.

## Target Set

A target set is the complete list of catalog-entry and collectible-variant pairs included in a collection.

## Collection Requirement

A collection requirement is a progress fact that a target must satisfy for the collection to consider that target complete. Requirements apply consistently to each target in a collection definition.

For example, a living collection normally requires storage, while a Pokédex collection normally requires registration.

## Missing

A target is missing when the user's Pokémon Record for that target does not satisfy at least one progress fact required by the collection. Missing is derived from the collection's requirements and the shared record; it is not an independent fact that users write directly.

## Living Collection

A living collection is a collection that tracks Pokémon in storage. It is a predefined model use case unless a user recreates it as a custom collection.

## Pokédex Collection

A Pokédex collection is a collection that tracks Pokémon registered in the user's Pokédex. It is a predefined model use case unless a user recreates it as a custom collection.

## Bulk Update

A bulk update records or clears a progress fact on multiple Pokémon Records selected by a supported shared catalog characteristic, such as region or form. The selection identifies the affected catalog entries and standard or shiny variants.

The update is applied only after the user sees the affected target set and is never inferred from a display name or Pokédex number.

## Import

An import translates an external source of Pokémon data or collection intentions, such as a searchstring or spreadsheet, into updates to Pokémon Records or collections. An import does not bypass collection requirements or domain event behavior.

## Trade Searchstring

A trade searchstring is a generated, copyable representation of a collection's missing targets for use on a trade platform. It is derived from the collection and is not stored as a substitute for the missing list.

The output format determines whether collectible variants can be represented. If a target variant cannot be represented, that limitation is stated rather than silently omitted.

