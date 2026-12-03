{
  description = "skill-creator — Anthropic's official skill for authoring, evaluating, and iterating on Claude Code skills (wraps anthropics/skills' skill-creator subdir).";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    anthropics-skills-src = {
      url = "github:anthropics/skills";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      agent-skills-nix,
      anthropics-skills-src,
      ...
    }:
    {
      inherit
        (import ./default.nix {
          inherit nixpkgs agent-skills-nix;
          src = anthropics-skills-src;
        })
        packages
        ;
    };
}
