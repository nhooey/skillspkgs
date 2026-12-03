{
  description = "clojure-skills — Claude Code skill for structural Clojure editing, nREPL evaluation and clojure-lsp navigation (wraps chaploud/clojure-skills).";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    clojure-skills-src = {
      url = "github:chaploud/clojure-skills";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      agent-skills-nix,
      clojure-skills-src,
      ...
    }:
    {
      inherit
        (import ./default.nix {
          inherit nixpkgs agent-skills-nix;
          src = clojure-skills-src;
        })
        packages
        ;
    };
}
