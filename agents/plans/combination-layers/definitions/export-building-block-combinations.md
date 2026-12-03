---
state: proposed
touches: [sources/combinations/families.nix, sources/combinations/flake.nix, tests/]
---

# Export the building blocks as combinations

## Observed state

`inputBumping`, `shippedDefaults`, and `changelogs` are private `let` bindings inside `sources/combinations/families.nix`, and the other shared skill sets are not exported as standalone combinations.
See the [survey](../../../reports/2026-11-20-skills-devshell-survey.md).

## Desired state

- Each shared building block (`skill-authoring`, `input-bumping`, `releases`, `github-policy`, `python`, `development-workflow`, and the candidate `nix-clojure`) is exported as `combinations.<name>` from `sources/combinations/flake.nix`.
- Each block has an expected-skills list beside `tests/combination-base-skills.txt` with a test that fails when its skills differ.
- A test confirms that no block holds a `base` skill.

## Transition

- Check that `mkDevshellSkillsFlake` accepts a family and a block side by side and verify how it treats a duplicate.
- Convert the `let` bindings in `sources/combinations/families.nix` (`inputBumping`, `shippedDefaults`, `changelogs`) into `mk` combinations and export them alongside the new blocks from [the end state](../combinations-layered-from-building-blocks.md).
- Add expected-skills lists and overlap tests under `tests/`.
