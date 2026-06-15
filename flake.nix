{
  description = "FDF Standard Library - Utility QML Components";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
    flake-utils.url = "github:numtide/flake-utils";
  };
  outputs = { self, nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let pkgs = nixpkgs.legacyPackages.${system};
      in {
        packages = {
          stdlib = pkgs.stdenv.mkDerivation {
            name = "stdlib";
            src = ./.;
            dontConfigure = true;
            dontBuild = true;
            installPhase = ''
              mkdir -p $out/stdlib
              cp -r ./*.qml $out/stdlib/
              cp ./qmldir $out/stdlib/
            '';
          };
          default = self.packages.${system}.stdlib;
        };
      });
}
