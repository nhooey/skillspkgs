# agent-skills-nixpkgs

A Nix aggregator for [Claude Code Agent Skills](https://docs.claude.com/), packaged across three categories:

1. **Vendored third-party skills** (`pkgs/`) — upstream repos that don't ship a Nix flake, wrapped here.
2. **Aggregated first-party repos** (`sources/aggregated/`) — `nhooey` repos that ship their own flake, merged in.
3. **Combinations** (`sources/combinations/`) — curated unions of skills already provided by (1) and (2).

The build/install/uninstall/preview/reap logic lives in [`nhooey/agent-skills-nix`](https://github.com/nhooey/agent-skills-nix); this repo wires it together.

## Category 1 — vendored third-party wrappers (`pkgs/`)

Each subdirectory under `pkgs/` is a thin wrapper that:

- Pins an upstream repo whose authors don't ship a Nix flake.
- Delegates the skill build + install/uninstall/preview/reap apps to `agent-skills-nix` via `lib.mkSkillFlake`.
- Can be installed independently as a standalone flake — no aggregation step required.

See [`pkgs/README.md`](./pkgs/README.md) for the wrapper charter, the wrapper template, and pinning rules. That subdirectory is wrappers-only.

### Quick start

#### Imperative install (*without* Nix Flakes)

```bash
nix run github:nhooey/agent-skills-nixpkgs?dir=pkgs/humanizer#install
```

That symlinks the skill into `~/.claude/skills/humanizer/`, registers a per-user GC root so the store path won't be garbage-collected, and writes an entry into `~/.claude/skills/.flake-skills-lock.json`. Other apps available per skill (from `agent-skills-nix`):

```bash
nix run github:nhooey/agent-skills-nixpkgs?dir=pkgs/humanizer            # preview (read-only, default)
nix run github:nhooey/agent-skills-nixpkgs?dir=pkgs/humanizer#install    # install (symlink + GC root)
nix run github:nhooey/agent-skills-nixpkgs?dir=pkgs/humanizer#install -- --profile  # via nix profile
nix run github:nhooey/agent-skills-nixpkgs?dir=pkgs/humanizer#uninstall  # remove
nix run github:nhooey/agent-skills-nixpkgs?dir=pkgs/humanizer#reap       # clean up dead managed entries
nix build github:nhooey/agent-skills-nixpkgs?dir=pkgs/humanizer          # produce ./result
```

#### Declarative install via home-manager (with Nix Flakes)

```nix
{
  inputs = {
    agent-skills-nixpkgs.url = "github:nhooey/agent-skills-nixpkgs";
    humanizer.url = "github:nhooey/agent-skills-nixpkgs?dir=pkgs/humanizer";
  };
  outputs = { agent-skills-nixpkgs, humanizer, ... }: {
    homeConfigurations.<name> = home-manager.lib.homeManagerConfiguration {
      modules = [
        agent-skills-nixpkgs.homeManagerModules.default
        ({ pkgs, ... }: {
          programs.agent-skills = {
            enable = true;
            skills = [
              humanizer.packages.${pkgs.stdenv.hostPlatform.system}.default
            ];
          };
        })
      ];
    };
  };
}
```

The home-manager module symlinks every skill listed in `programs.agent-skills.skills` into `programs.agent-skills.target` (default `~/.claude/skills`).

## Category 2 — aggregated first-party repos (`sources/aggregated/`)

Unlike category 1, these are `nhooey` repos that **ship their own Nix flake**. `agent-skills-nixpkgs` aggregates them by merging each repo's `packages` / `legacyPackages` into its own outputs, so that

```bash
nix run github:nhooey/agent-skills-nixpkgs#<name>
```

works for any package any aggregated repo exposes. Name collisions are last-write-wins; rename in the source repo to disambiguate.

### Adding an aggregated repo

Every flake **input** that isn't listed in `infrastructureInputs` (the inputs that power this flake itself) is treated as a downstream repo to aggregate. To add one, declare a single input block. Because there are two flakes in play (see below), **the same input must be declared in both files, kept in sync**:

- [`flake.nix`](./flake.nix) — the root flake, which does the real aggregation.
- [`sources/aggregated/flake.nix`](./sources/aggregated/flake.nix) — a standalone `?dir=sources/aggregated` face.

```nix
# in BOTH flake.nix and sources/aggregated/flake.nix
<repo-name> = {
  url = "github:nhooey/<repo-name>";
  inputs.nixpkgs.follows = "nixpkgs";
  # Add `inputs.agent-skills-nix.follows = "agent-skills-nix";` only if the repo
  # depends on agent-skills-nix — it keeps every repo on one agent-skills-nix rev so
  # consumers don't see multiple agent-skills-nix nodes drift apart in their lock.
};
```

`nix-gstack` is an example of an aggregated input that does **not** follow `agent-skills-nix` (it doesn't depend on it); `coding-agent-skills`, `git-skills`, and `nix-skills` do.

After editing, run `nix flake lock` in each directory so both `flake.lock` files pin the new input.

Both locks must also pin each repo (and `agent-skills-nix`) at the same rev: the root's `checks.<system>.aggregated-subflake-in-sync` fails when the sub-flake declares a different repo set or has drifted. `skillspkgs sync-aggregated` pins the sub-flake to the root's revs. The sub-flake's own `nix flake check` evaluates it as a dev-shell skills source. The root `nix flake check` runs the same check over the root's copy of the aggregated repos (`checks.<system>.aggregated-as-skills-source`); `skillspkgs check-aggregated` runs it on the sub-flake itself, against its own lock.

### Bumping aggregated repos

```bash
skillspkgs bump-chain -m "Brings in the PR watcher's ask-once answers." \
  --devshell ~/git/nhooey/nhooey-mynixos/skills-devshell \
  git-skills nix-skills
```

`skillspkgs bump-chain` moves each named repo to its newest commit in both locks and builds every `agent-skills-nhooey-*-all` package. It then merges one PR here for all of them, and one in `nur-packages` that moves its `skillspkgs` lock.

A project's skills dev shell pins skill repos in its own lock rather than through `agent-skills-nixpkgs`, so a skill installed only there, such as `nix-flakes`, never changes with the chain. Each `--devshell` directory, or each one in the colon-separated `SKILLS_DEVSHELLS`, gets the named repos it declares updated too: through a merged PR when its repo has an `origin` remote, and as a commit on its current branch when it doesn't.

### Why the input is declared twice

The root flake never reads the sub-flake's `flake.nix`. It plain-`import`s `sources/aggregated/default.nix` and passes its own (much larger) input set. The sub-flake under `sources/aggregated/` exists only to give that subpath a standalone, buildable `?dir=sources/aggregated` face, so it re-declares the category-2 repos explicitly. Each flake therefore needs its own copy of the input.

The root uses plain `import` rather than `path:` / `?dir=` sub-flake inputs because Garnix's evaluator rejects `path:` flake inputs when this flake is consumed transitively (e.g. from `nur-packages`). The standalone sub-flakes remain on disk purely for direct `github:nhooey/agent-skills-nixpkgs?dir=<path>` consumption.

## Category 3 — combinations (`sources/combinations/`)

Curated unions of skills already provided by categories 1 and 2, built via `agent-skills-nix.lib.mkCombination` in `sources/combinations/<name>.nix`. Each combination is exposed under its own `combinations.<name>` output and is deliberately kept **out** of `packages.<sys>`. Other repos can import a combination directly, or use it as a `{ source = …; }` member of a larger combination.

[`sources/combinations/families.nix`](./sources/combinations/families.nix) holds one combination per repository family, each built on `base`:

| Combination                        | Adds to `base`                                                                                           |
| ---------------------------------- | -------------------------------------------------------------------------------------------------------- |
| `base`                             | Git, GitHub, `nix-flakes`, `code-hygiene-line-breaks-for-reading`, `design-hygiene-names-from-precedent`, `design-hygiene-refactoring-and-prefactoring`, `software-design-declarative-plan-graph`, and the project-level coding-agent skills |
| `skill-collections`                | Skill authoring: humanizer, skill-creator, superpowers, `skill-authoring-write-for-a-capable-model`, Python style for bundled scripts |
| `skill-packaging`                  | `skill-collections`, plus `nix-flake-recursive-bump-input-versions`                                      |
| `nix-tooling`                      | `nix-flake-recursive-bump-input-versions`, `nix-language-packaging`, `config-hygiene-shipped-defaults`, `update-changelog` |
| `claude-code-tools`                | `coding-agent-plugin-authoring`, `config-hygiene-shipped-defaults`, `design-hygiene-parsers-over-regular-expressions`, `update-changelog`, `typescript-strict`, `typescript-hygiene-functional-style` |
| `applications`                     | `config-hygiene-shipped-defaults`, `update-changelog`                                                    |
| `browser-extensions-and-game-mods` | `config-hygiene-shipped-defaults`                                                                        |
| `configuration`                    | The `github-policy-*` skills, `nix-flake-recursive-bump-input-versions`                                  |
| `content`                          | —                                                                                                        |

A repository's skills dev shell takes its family's combination as its one source, and adds a source of its own only for a language or tool the rest of its family doesn't use. `nix flake check` builds every combination (`checks.<system>.combination-<name>`), so a skill name a collection no longer has fails the check.

## Dev shell

`nix develop` enters the dev shell and reconciles the skills `skills-devshell/` declares. It carries these commands; `menu` lists them:

| Command                  | What it does                                                                     |
|--------------------------|----------------------------------------------------------------------------------|
| `check`                  | Run `nix flake check`                                                            |
| `skillspkgs`             | Bump skill inputs and keep the locks in step; `skillspkgs --help` lists them     |
| `fmt`                    | Format the tree with treefmt                                                     |
| `update-flake`           | Update all flake inputs and rewrite `flake.lock`                                 |
| `reconcile-skills`       | Install, update and sweep the dev shell's skills, as entering it does            |
| `update-skills-devshell` | Bump the `skills-devshell/` lock (the skill set), then reconcile the skills      |
| `reap-skills`            | Remove every skill the dev shell installed (`--yes` skips the prompt)            |

## How it relates to other repos

- **[`nhooey/agent-skills-nix`](https://github.com/nhooey/agent-skills-nix)** — the library. Provides `mkSkillFlake`, `mkAllSkillsFlake`, `mkAggregateSkillsFlake`, `mkCombination`, and `mkSkillsEnv`. Consumed by this repo and by the first-party content repos.
- **[`nhooey/nix-skills`](https://github.com/nhooey/nix-skills)** — first-party skill content the author maintains, using `mkAllSkillsFlake`. A good reference for authoring your own skills repo; `nix flake init -t github:nhooey/agent-skills-nixpkgs` scaffolds one.
- **`nhooey/agent-skills-nixpkgs`** (this repo) — aggregates all three categories above.
