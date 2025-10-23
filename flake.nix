{
  description = "Environment with esphomeflasher";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        esphomeflasher = pkgs.python3Packages.buildPythonPackage rec {
          pname = "esphomeflasher";
          version = "1.4.0";
          format = "setuptools";

          # fetch from github
          src = pkgs.fetchFromGitHub {
            owner = "esphome";
            repo = "esphome-flasher";
            rev = "${version}";
            # rev = "1.4.0";
            # rev = "1.4.0-rc1";
            sha256 = "sha256-hCUADsjLhJHRKoQSMlWWElgsKEy2HINnziBq2sEmDWk=";
          };
          # src = pkgs.python3Packages.fetchPypi {
          #   inherit pname version;
          #   # sha256 = "sha256-kv8S4aUdc6HMqmnZdzqc8bmba/eWja9Y+RLiIcgNpoY=";
          #   sha256 = "";
          # };

          propagatedBuildInputs = with pkgs; [
            pkg-config
            gtk3.dev
          ];

          doCheck = false;
        };
        esptool = pkgs.python3Packages.buildPythonPackage rec {
          pname = "esptool";
          # version = "4.8.1";
          version = "3.2";
          format = "setuptools";

          src = pkgs.python3Packages.fetchPypi {
            inherit pname version;
            # sha256 = "sha256-3E7ya2WeGo3LAZFHwOptlJgLNN6Z++CRIceUHIslRTE=";
            sha256 = "9638ff11c68e621e08e7c3335d4fd9d70b2ddcf7caae778073cd8cc27be1216f";
          };

          # propagatedBuildInputs = with pkgs; [
          #   pkg-config
          #   gtk3.dev
          # ];

          doCheck = false;
        };
        # serial = pkgs.python3Packages.buildPythonPackage rec {
        #   pname = "serial";
        #   version = "0.0.97";
        #   format = "wheel";
        #   src = pkgs.fetchurl {
        #     url = "https://files.pythonhosted.org/packages/1f/51/6a260c498162c37d0759f3759b7647a10d8d30caba1cfc9aa4b5b1f0d08b/serial-0.0.97-py2.py3-none-any.whl";
        #     sha256 = "e887f06e07e190e39174b694eee6724e3c48bd361be1d97964caef5d5b61c73b";
        #     # sha256 = "sha256-3E7ya2WeGo3LAZFHwOptlJgLNN6Z++CRIceUHIslRTE=";
        #   };
        #   # src = pkgs.python3Packages.fetchPypi rec {
        #   #   inherit pname version format;
        #   #   sha256 = "e887f06e07e190e39174b694eee6724e3c48bd361be1d97964caef5d5b61c73b";
        #   #   dist = "py2.py3-none-any";
        #   #   # sha256 = "sha256-VCFQoSfdv17SrMOmrEzoB8vNrjsZes94W72mVlyU+Eg=";
        #   #   # dist = python;
        #   #   # python = "py2.py3";
        #   # };
        # };
        pythonWithPackages = pkgs.python3.withPackages (ps: [
          esptool
          esphomeflasher
          ps.intelhex
          ps.pyserial
          ps.requests
          # ps.future
          # ps.iso8601
          # ps.pyyaml
        ]);
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            pythonWithPackages
          ];

          shellHook = ''
            # python -m venv .venv
            # source .venv/bin/activate
            # PATH=$(pwd)/.venv/bin:$PATH
            # export PATH

            # if ! [ -f .venv/bin/esphomeflasher ]; then
            #   pip install wxpython
            #   pip install esphomeflasher
            # fi

            # exit_shell() {
            #   deactivate
            # }
            # trap exit_shell EXIT
          '';
        };
      }
    );
}

