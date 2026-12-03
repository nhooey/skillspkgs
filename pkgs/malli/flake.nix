{
  description = "malli — Claude Code skill for Malli data schemas in Clojure (wraps stoating/clojure-malli-skill).";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    clojure-malli-skill-src = {
      url = "github:stoating/clojure-malli-skill";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      agent-skills-nix,
      clojure-malli-skill-src,
      ...
    }:
    {
      inherit
        (import ./default.nix {
          inherit nixpkgs agent-skills-nix;
          src = clojure-malli-skill-src;
        })
        packages
        ;
    };
}
