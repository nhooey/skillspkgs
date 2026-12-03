{
  description = "update-changelog — writes a changelog's Unreleased section from the commits since the last tag (wraps mitsuhiko/agent-stuff's skills/update-changelog).";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agent-stuff-src = {
      url = "github:mitsuhiko/agent-stuff";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      agent-skills-nix,
      agent-stuff-src,
      ...
    }:
    {
      inherit
        (import ./default.nix {
          inherit nixpkgs agent-skills-nix;
          src = agent-stuff-src;
        })
        packages
        ;
    };
}
