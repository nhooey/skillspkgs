{
  description = "agent-skills-nixpkgs dev-shell skill set — an isolated sub-flake invoked at RUNTIME by the root devShell, never a root input, so the skill sources live only in THIS flake's lock. It installs the skill-packaging family's combination, as sources/combinations/families.nix defines it.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    systems.url = "github:nix-systems/default";

    # The builder lib; it carries no skill inputs.
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # This repository's own per-family combinations, through their
    # standalone `?dir=sources/combinations` face. It follows `nixpkgs` but
    # not `agent-skills-nix`, so its sources keep their own compatible
    # builder.
    agent-skills-nixpkgs-combinations = {
      url = "github:nhooey/agent-skills-nixpkgs?dir=sources/combinations";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      agent-skills-nix,
      ...
    }@inputs:
    agent-skills-nix.lib.mkDevshellSkillsFlake {
      inherit nixpkgs;
      systems = import inputs.systems;
      name = "agent-skills-nixpkgs-devshell";
      envName = "agent-skills-nixpkgs-devshell";
      packagePrefix = "agent-skill-";
      sources = [
        { source = inputs.agent-skills-nixpkgs-combinations.combinations.skill-packaging; }
      ];
    };
}
