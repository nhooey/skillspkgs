---
state: proposed
needs: [export-building-block-combinations]
touches: [sources/combinations/families.nix, tests/]
---

# Families compose the building blocks

## Observed state

Family combinations in `sources/combinations/families.nix` assemble skill lists directly instead of composing exported building blocks, and `skill-collections` and `skill-packaging` include Python and superpowers skills.

## Desired state

- Each family is composed from `base` plus building blocks as listed in the families table in [the end state](../combinations-layered-from-building-blocks.md).
- `skill-collections` shrinks from 60 to 46 skills and `skill-packaging` from 61 to 47; the other families keep their content unchanged.

## Transition

- Rewrite each family in `sources/combinations/families.nix` as `base` plus blocks and update tests accordingly.
- Can ship in the same PR as [the export of the blocks](export-building-block-combinations.md).
