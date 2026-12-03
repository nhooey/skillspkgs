---
state: proposed
needs: [families-compose-building-blocks]
---

# Skill repositories take the narrowed collections

## Observed state

The 23 downstream skill repositories (19 collections and 4 packaging repositories other than this one) still lock `skillspkgs-combinations` to the pre-narrowed `skill-collections` and `skill-packaging` families.

## Desired state

- All 23 downstream skill repositories lock `skillspkgs-combinations` to the narrowed families.
- The 7 collections that track Python files (`coding-agent-skills`, `git-skills`, `nix-microsoft-skills`, `document-skills`, `mynixos-legacy-skills`, `legal-skills`, and `shell-skills`) also include the `python` block.

## Transition

- Bump the `skillspkgs-combinations` lock in each of the 23 downstream skill repositories, adding the `python` block in the same PR for the 7 Python-bearing collections.
- Bump this repository's own `skills-devshell` lock in a separate PR.
