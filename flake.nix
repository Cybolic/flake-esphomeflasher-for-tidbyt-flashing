{
  description = "Environment with esphomeflasher";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        esphomeflasher = pkgs.python3Packages.buildPythonPackage rec {
          pname = "esphomeflasher";
          version = "1.4.0";
          format = "setuptools";

          src = pkgs.fetchFromGitHub {
            owner = "esphome";
            repo = "esphome-flasher";
            rev = "${version}";
            sha256 = "sha256-hCUADsjLhJHRKoQSMlWWElgsKEy2HINnziBq2sEmDWk=";
          };

          propagatedBuildInputs = with pkgs; [
            pkg-config
            gtk3.dev
          ];

          doCheck = false;
        };
        esptool = pkgs.python3Packages.buildPythonPackage rec {
          pname = "esptool";
          version = "3.2";
          format = "setuptools";

          src = pkgs.python3Packages.fetchPypi {
            inherit pname version;
            sha256 = "9638ff11c68e621e08e7c3335d4fd9d70b2ddcf7caae778073cd8cc27be1216f";
          };

          doCheck = false;
        };
        pythonWithPackages = pkgs.python3.withPackages (ps: [
          esptool
          esphomeflasher
          ps.intelhex
          ps.pyserial
          ps.requests
        ]);
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = [ pythonWithPackages ];

          shellHook = ''
            echo "esphomeflasher and esptool are available in this shell."
            echo "If you're flashing a Tidbyt 2, please check the REAME.md for instructions."
          '';
        };
      }
    );
}

