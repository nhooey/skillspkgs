---
state: proposed
needs: [export-building-block-combinations]
touches: [sources/combinations/authoring.nix, sources/combinations/authoring-with-git.nix]
---

# Retire the authoring combinations

## Observed state

`sources/combinations/authoring.nix` and `sources/combinations/authoring-with-git.nix` remain exported even though the [survey](../../../reports/2026-11-20-skills-devshell-survey.md) found no consumers.

## Desired state

`authoring.nix` and `authoring-with-git.nix` are removed from `sources/combinations/`.

## Transition

- Re-check that no `.nix` file at any repository's default branch consumes `authoring` or `authoring-with-git`.
- Remove `sources/combinations/authoring.nix` and `sources/combinations/authoring-with-git.nix`.
