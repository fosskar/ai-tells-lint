{
  description = "ai-tells-lint: flag LLM writing tells in markdown prose and code comments";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixbot = {
      url = "github:Mic92/nixbot";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixbot,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
        "x86_64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
      treefmtFor = forAllSystems (pkgs: pkgs.treefmt.withConfig ./nix/treefmt.nix);
    in
    {
      # nixbot scheduled effects: flake input updates
      herculesCI = import ./nix/effects.nix {
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        inherit nixbot;
      };

      packages = forAllSystems (pkgs: rec {
        ai-tells-lint = pkgs.callPackage ./nix/package.nix { };
        default = ai-tells-lint;
      });

      treefmtModules.default = ./nix/treefmt-module.nix;

      checks = forAllSystems (
        pkgs:
        let
          inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) ai-tells-lint;
        in
        {
          formatting = treefmtFor.${pkgs.stdenv.hostPlatform.system}.check self;
          inherit ai-tells-lint;
          inherit (ai-tells-lint.passthru.tests) unit cli;
          treefmt-module = pkgs.callPackage ./nix/treefmt-module-test.nix {
            treefmtModule = self.treefmtModules.default;
          };
        }
      );

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.python3
            treefmtFor.${pkgs.stdenv.hostPlatform.system}
          ];
        };
      });

      formatter = forAllSystems (pkgs: treefmtFor.${pkgs.stdenv.hostPlatform.system});
    };
}
