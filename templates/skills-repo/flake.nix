{
  description = "<your-name>: a Claude Code skills repo built with agent-skills-nix.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, agent-skills-nix, ... }:
    agent-skills-nix.lib.mkAllSkillsFlake {
      inherit nixpkgs;
      # Owner namespaces the package keys (agent-skill-<owner>-<name>); the
      # installed skill names stay bare. Set it to your GitHub username, or
      # `namespaceFn = _: "";` to ship un-namespaced keys.
      source = {
        owner = "your-username";
      };
      skillsDir = ./skills;
    };
}
