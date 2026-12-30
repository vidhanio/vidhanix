{
  perSystem =
    {
      config,
      inputs',
      pkgs,
      system,
      ...
    }:
    {
      files.commentedFile.".envrc".text = ''
        # shellcheck shell=bash
        use flake
      '';

      devShells.default = pkgs.mkShell {
        allowSubstitutes = false;
        preferLocalBuild = true;

        inherit (config.pre-commit) shellHook;

        packages =
          with (pkgs.extend (
            _: _: {
              nix = inputs'.determinate.inputs.nix.packages.${system}.default;
            }
          )); [
            deploy-rs
            git
            just
            rom
            sops

            config.pre-commit.settings.package
            config.treefmt.build.wrapper
          ];
      };
    };
}
