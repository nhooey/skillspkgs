{
  description = "tla-check — write TLA+ specs and TLC configs from a design, run TLC and report counterexamples with their bounds and assumptions (wraps younes-io/agent-skills's plugins/tla-workbenches/skills/tla-check).";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    younes-io-agent-skills-src = {
      url = "github:younes-io/agent-skills";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      agent-skills-nix,
      younes-io-agent-skills-src,
      ...
    }:
    {
      inherit
        (import ./default.nix {
          inherit nixpkgs agent-skills-nix;
          src = younes-io-agent-skills-src;
        })
        packages
        ;
    };
}
