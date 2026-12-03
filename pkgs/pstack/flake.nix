{
  description = "pstack formal verification — create-formal-verification-skill picks the code where a bug costs most and leaves a verify skill for it; maintain-formal-verification-skill keeps that verification in step with the code (wraps cursor/plugins's pstack/skills, patched).";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    cursor-plugins-src = {
      url = "github:cursor/plugins";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      agent-skills-nix,
      cursor-plugins-src,
      ...
    }:
    {
      inherit
        (import ./default.nix {
          inherit nixpkgs agent-skills-nix;
          src = cursor-plugins-src;
        })
        packages
        ;
    };
}
