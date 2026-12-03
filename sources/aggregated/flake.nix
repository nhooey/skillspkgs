{
  description = "agent-skills-nixpkgs aggregated category — merges first-party nhooey repos that ship their own Nix flake.";

  # Standalone `?dir=sources/aggregated` face only. The root flake never reads
  # this — it plain-`import`s ./default.nix, passing its own (much larger) input
  # set. Here we re-declare the category-2 repos explicitly so the fold has
  # something concrete to merge and `?dir=` stays buildable + self-documenting.
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    systems.url = "github:nix-systems/default";
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    coding-agent-skills = {
      url = "github:nhooey/coding-agent-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        agent-skill-flake.follows = "agent-skills-nix";
      };
    };
    data-skills = {
      url = "github:nhooey/data-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        agent-skill-flake.follows = "agent-skills-nix";
      };
    };
    document-skills = {
      url = "github:nhooey/document-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        agent-skill-flake.follows = "agent-skills-nix";
      };
    };
    git-skills = {
      url = "github:nhooey/git-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        agent-skill-flake.follows = "agent-skills-nix";
      };
    };
    macos-skills = {
      url = "github:nhooey/macos-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        agent-skill-flake.follows = "agent-skills-nix";
      };
    };
    nix-gstack = {
      url = "github:nhooey/nix-gstack";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-microsoft-skills = {
      url = "github:nhooey/nix-microsoft-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        agent-skill-flake.follows = "agent-skills-nix";
      };
    };
    nix-skills = {
      url = "github:nhooey/nix-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        agent-skill-flake.follows = "agent-skills-nix";
      };
    };
    python-skills = {
      url = "github:nhooey/python-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        agent-skill-flake.follows = "agent-skills-nix";
      };
    };
    rust-skills = {
      url = "github:nhooey/rust-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        agent-skill-flake.follows = "agent-skills-nix";
      };
    };
    shell-skills = {
      url = "github:nhooey/shell-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        agent-skill-flake.follows = "agent-skills-nix";
      };
    };
    skill-authoring-skills = {
      url = "github:nhooey/skill-authoring-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        agent-skill-flake.follows = "agent-skills-nix";
      };
    };
    software-design-skills = {
      url = "github:nhooey/software-design-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        agent-skill-flake.follows = "agent-skills-nix";
      };
    };
    typescript-skills = {
      url = "github:nhooey/typescript-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        agent-skill-flake.follows = "agent-skills-nix";
      };
    };
    writing-skills = {
      url = "github:nhooey/writing-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        agent-skill-flake.follows = "agent-skills-nix";
      };
    };
    xtdb-skills = {
      url = "github:nhooey/xtdb-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        agent-skill-flake.follows = "agent-skills-nix";
        skill-authoring-skills.inputs = {
          systems.follows = "systems";
          agent-skill-flake.follows = "agent-skills-nix";
        };
      };
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      systems,
      agent-skills-nix,
      ...
    }@inputs:
    let
      forSystems = nixpkgs.lib.genAttrs (import systems);
      aggregated = import ./default.nix {
        inherit nixpkgs inputs;
        # `systems` powers the fanout, not a downstream repo to aggregate, so it
        # joins the infrastructure set the fold removes before merging.
        infrastructureInputs = [
          "self"
          "nixpkgs"
          "systems"
          "agent-skills-nix"
        ];
      };
    in
    {
      packages = forSystems (system: aggregated.aggregatedFor "packages" system);
      legacyPackages = forSystems (system: aggregated.aggregatedFor "legacyPackages" system);

      # Consume this flake as a dev-shell skills source, the way a repo's
      # `skills-devshell/` sub-flake does, so `nix flake check` here fails if
      # this face stops working as one (e.g. a locked repo rev that no longer
      # evaluates under the pinned agent-skills-nix). Referencing the reconcile
      # app builds it over every skill this face exposes.
      checks = forSystems (
        system:
        let
          devshell = agent-skills-nix.lib.mkDevshellSkillsFlake {
            inherit nixpkgs;
            systems = [ system ];
            name = "aggregated-check";
            sources = [ { source = self; } ];
          };
        in
        {
          as-skills-source = nixpkgs.legacyPackages.${system}.writeText "aggregated-as-skills-source" (
            builtins.toJSON {
              packages = builtins.attrNames devshell.packages.${system};
              reconcile = devshell.apps.${system}.reconcile.program;
            }
          );
        }
      );
    };
}
