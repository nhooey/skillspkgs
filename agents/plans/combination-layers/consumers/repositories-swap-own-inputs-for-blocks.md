---
state: proposed
needs: [export-building-block-combinations]
---

# Repositories swap their own inputs for blocks

## Observed state

Six repositories add a separate `python-skills` input solely for `python-hygiene-functional-style`, and one private configuration repository also lists two picks that `base` already includes.

## Desired state

- The 6 repositories (`agentree-statusline`, `jellyfin-settings`, `nix-github-actions-cache-bench`, `nix-jetbrains-project-setup`, `orbstack-machine-nixos-flakes`, and one private configuration repository) take the `python` block instead of a dedicated `python-skills` input.
- The private configuration repository drops its 2 duplicate picks (`questions-as-first-class-prompts` and `route-feedback-to-skills-over-memory`) already provided by `base`.

## Transition

- Update each repository's `skills-devshell` flake and lock file to use the `python` block and drop redundant inputs and picks.
