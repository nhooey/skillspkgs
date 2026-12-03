{
  description = "humanizer — Claude Code skill that removes signs of AI-generated writing (wraps blader/humanizer).";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    humanizer-src = {
      url = "github:blader/humanizer";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      agent-skills-nix,
      humanizer-src,
      ...
    }:
    {
      inherit
        (import ./default.nix {
          inherit nixpkgs agent-skills-nix;
          src = humanizer-src;
        })
        packages
        ;
    };
}
