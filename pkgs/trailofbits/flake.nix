{
  description = "trailofbits — Claude Code security-audit skills from trailofbits/skills (vulnerability scanners, fuzzing/testing-handbook guidance, static analysis, cryptography review).";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    trailofbits-skills-src = {
      url = "github:trailofbits/skills";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      agent-skills-nix,
      trailofbits-skills-src,
      ...
    }:
    {
      inherit
        (import ./default.nix {
          inherit nixpkgs agent-skills-nix;
          src = trailofbits-skills-src;
        })
        packages
        ;
    };
}
