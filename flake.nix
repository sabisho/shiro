{
  description = "Blood 0.0.26 development shell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    blood-nix = {
      url = "github:grisetio/blood-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    blood-nix,
  }: let
    forAllSystems = nixpkgs.lib.genAttrs (builtins.attrNames blood-nix.packages);
  in {
    devShells = forAllSystems (system: {
      default = blood-nix.lib.${system}.mkDevShell {
        src = ./.;
        buildInputs = [blood-nix.packages.${system}.blood-ui];
      };
    });
  };
}
