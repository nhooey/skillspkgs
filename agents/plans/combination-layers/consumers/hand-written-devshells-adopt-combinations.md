---
state: proposed
needs: [export-building-block-combinations]
---

# Hand-written dev shells adopt combinations

## Observed state

Five repositories predate the family combinations and maintain hand-written skill dev shells: `chrome-extension-declarative-tab-groups`, `nix-devshell-cached-exports`, `nix-worktrees`, `claude-in-nix-devshell`, and one private application repository.
`nix-worktrees` still points at the old `skills-git` and `skills-nix` repositories, the private application repository uses `sources/aggregated` with 11 superpowers skills, and `claude-in-nix-devshell` is on `origin/main` and idle since 2026-10-19.

## Desired state

Each of the 5 repositories (as agreed) declares its skills through a family combination plus any needed building blocks (including `development-workflow` for the private application repository).

## Transition

- Migrate each agreed repository's hand-written dev shell to a family combination plus building blocks and update its lock file.
