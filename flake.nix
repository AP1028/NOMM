{
  description = "Nix flake for Nuclear Option Mod Manager (NOMM)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = {
    self,
    nixpkgs,
  }: let
    systems = ["x86_64-linux"];
    forAllSystems = nixpkgs.lib.genAttrs systems;
  in {
    packages = forAllSystems (
      system: let
        pkgs = import nixpkgs {inherit system;};
        nomm = pkgs.callPackage ./nix/package.nix {};
      in {
        inherit nomm;
        default = nomm;
      }
    );

    apps = forAllSystems (
      system: let
        nomm = self.packages.${system}.nomm;
      in {
        default = {
          type = "app";
          program = "${nomm}/bin/nomm";
        };
      }
    );

    overlays.default = final: _prev: {
      nomm = final.callPackage ./nix/package.nix {};
    };

    nixosModules = {
      default = import ./nix/module.nix {inherit self;};
      nomm = self.nixosModules.default;
    };
  };
}
