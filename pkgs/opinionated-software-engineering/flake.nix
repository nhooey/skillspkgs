{
  description = "opinionated-software-engineering — the six SICP-grounded software-engineering skills (software-engineer, TDD, functional/OOP/logic programming, git) from the opinionated-software-engineering plugin of Pyroxin/opinionated-claude-skills.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    opinionated-claude-skills-src = {
      url = "github:Pyroxin/opinionated-claude-skills";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      agent-skills-nix,
      opinionated-claude-skills-src,
      ...
    }:
    {
      inherit
        (import ./default.nix {
          inherit nixpkgs agent-skills-nix;
          src = opinionated-claude-skills-src;
        })
        packages
        ;
    };
}
