{
  description = "shadow-cljs — Claude Code skill for the shadow-cljs ClojureScript build tool (wraps stoating/clojure-shadow-cljs-skill).";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    clojure-shadow-cljs-skill-src = {
      url = "github:stoating/clojure-shadow-cljs-skill";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      agent-skills-nix,
      clojure-shadow-cljs-skill-src,
      ...
    }:
    {
      inherit
        (import ./default.nix {
          inherit nixpkgs agent-skills-nix;
          src = clojure-shadow-cljs-skill-src;
        })
        packages
        ;
    };
}
