---
state: proposed
---

# Combination layers migration waves

## Observed state

None of the combination building-block PRs or downstream repository rollout waves have started yet.

## Desired state

All required and agreed optional waves land in order without any consumer losing a skill between bumps (25 required PRs, up to 36 total; cost to be estimated against the user's weekly limit).

## Transition

- **PR 1, agent-skills-nixpkgs:** land [the export](definitions/export-building-block-combinations.md) and [the families' composition](definitions/families-compose-building-blocks.md), and [the retirement of the authoring combinations](definitions/retire-authoring-combinations.md) if agreed.
  No pack bump is needed, unless `skill-authoring-skills` becomes an input.
- **PR 2, agent-skills-nixpkgs:** bump its own `skills-devshell` lock once PR 1 is merged.
- **Wave A, required, 23 PRs, any order, one per repository:** bump the other 4 packaging repositories and the 19 collections per [the narrowed collections](consumers/skill-repositories-take-narrowed-collections.md).
  Each is a lock bump; 7 also add the `python` block.
  Nothing changes for a repository until its own bump, so no repository loses a skill in between.
- **Wave B, optional, 6 PRs:** perform [the swap of own inputs for blocks](consumers/repositories-swap-own-inputs-for-blocks.md) (flake edit plus lock).
- **Wave C, optional, 5 PRs:** migrate [the hand-written dev shells](consumers/hand-written-devshells-adopt-combinations.md).
- **No bump needed:** skip the 13 repositories in `nix-tooling`, `claude-code-tools`, `applications`, `configuration`, and browser extensions with no change, since their family content is identical.
