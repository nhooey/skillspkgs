{
  description = "rust-best-practices — idiomatic Rust practice from Apollo GraphQL's handbook: ownership, errors, Clippy, testing, dispatch (wraps apollographql/skills's skills/rust-best-practices).";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    apollographql-skills-src = {
      url = "github:apollographql/skills";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      agent-skills-nix,
      apollographql-skills-src,
      ...
    }:
    {
      inherit
        (import ./default.nix {
          inherit nixpkgs agent-skills-nix;
          src = apollographql-skills-src;
        })
        packages
        ;
    };
}
