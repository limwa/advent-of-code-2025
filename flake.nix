{
  description = "A basic flake for Rust development with Nix and NixOS";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    utils.url = "github:limwa/nix-flake-utils";

    # Needed for shell.nix
    flake-compat.url = "github:edolstra/flake-compat";

    rust-overlay.url = "github:oxalica/rust-overlay";
    rust-overlay.inputs.nixpkgs.follows = "nixpkgs";
    
    aoc-cli.url = "github:limwa/aoc-cli";
    aoc-cli.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = {
    self,
    nixpkgs,
    utils,
    rust-overlay,
    aoc-cli,
    ...
  }:
    utils.lib.mkFlakeWith {
      forEachSystem = system: rec {
        inherit system;
        
        outputs = utils.lib.forSystem self system;

        pkgs = import nixpkgs {
          inherit system;
          overlays = [(import rust-overlay)];
        };

        rust-toolchain = pkgs.rust-bin.stable.latest.complete;
      };
    } {
      formatter = {pkgs, ...}: pkgs.alejandra;

      devShells = utils.lib.invokeAttrs {
        default = {outputs, ...}: outputs.devShells.rust;

        # Rust development shell
        rust = {
          system,
          pkgs,
          rust-toolchain,
          ...
        }:
          pkgs.mkShell {
            meta.description = "A development shell with Rust";

            packages = [
              rust-toolchain
              aoc-cli.packages.${system}.cli
            ];
          };
      };

      packages = let
        mkDay = day: let
          folderName = "day${toString day}";
        in
          {
            pkgs,
            rust-toolchain,
            ...
          }:
            pkgs.writeShellApplication {
              name = "aoc2025-${folderName}";
              runtimeInputs = [pkgs.git rust-toolchain];

              text = ''
                cd "$(git rev-parse --show-toplevel)"
                cd "${folderName}"
                cargo test -r -p "${folderName}"
                cargo run -r -p "${folderName}" -- "$@"
              '';
            };
      in
        utils.lib.invokeAttrs {
          day1 = mkDay 1;
        };
    };
}
