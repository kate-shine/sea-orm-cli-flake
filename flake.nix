{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    rust-flake = {
      url = "github:juspay/rust-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    crane.url = "github:ipetkov/crane";
  };

  outputs =
    inputs@{
      parts,
      ...
    }:
    let
      projectName = "sea-orm";
      crateName = "sea-orm-cli";
    in
    parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];
      imports = [
      ];

      perSystem =
        {
          config,
          pkgs,
          self',
          ...
        }:
        let
          crate-src = pkgs.fetchCrate {
            pname = crateName;
            version = "2.0.0-rc.30";
            sha256 = "sha256-rG7BygsEEbmHcM3t9FlzNUsX7tfoyZkmCtBB4wakZso=";
          };
          craneLib = inputs.crane.mkLib pkgs;
          commonArgs = {
            src = crate-src;
            strictDeps = true;
            doCheck = false;
            nativeBuildInputs = with pkgs; [ pkg-config ];
            buildInputs = with pkgs; [
              openssl
            ];
          };

          sea-orm-cli = craneLib.buildPackage (
            commonArgs
            // {
              cargoArtifacts = craneLib.buildDepsOnly commonArgs;
            }
          );

        in
        {

          packages = { inherit sea-orm-cli; };
          packages.default = self'.packages.sea-orm-cli;
        };
    };
}
