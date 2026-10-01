{
  description = "conflix";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  inputs.flake-utils.url = "github:numtide/flake-utils";

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        # need to match Stackage LTS version
        # from stack.yaml snapshot
        hPkgs = pkgs.haskell.packages."ghc9103";

        devTools =
          with hPkgs;
          [
            hlint
            haskell-language-server
            stack-wrapped
          ]
          ++ (with pkgs; [
            fourmolu # NOTE: putting this here get a prebuilt version
            # for swagger
            xz
            # for api
            libpq
            libwebp
            # for scanner
            pcre
            # linker
            pkg-config
            zlib
            # sql tools
            sleek
          ]);

        stack-wrapped = pkgs.symlinkJoin {
          name = "stack"; # will be available as the usual `stack` in terminal
          paths = [ pkgs.stack ];
          buildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/stack \
              --add-flags "\
                --no-nix \
                --system-ghc \
                --no-install-ghc \
              "
          '';
        };
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = devTools;
          # https://github.com/NixOS/nixpkgs/blob/d64780ea0e22b5f61cd6012a456869c702a72f20/pkgs/development/haskell-modules/generic-stack-builder.nix#L38
          LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath devTools;
        };
      }
    );
}
