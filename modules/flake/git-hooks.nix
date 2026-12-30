{ inputs, lib, ... }:
{
  imports = [
    inputs.git-hooks.flakeModule
  ];

  perSystem =
    { config, pkgs, ... }:
    {
      pre-commit.settings.hooks = {
        deadnix = {
          enable = true;
          settings.edit = true;
        };
        ruff.enable = true;
        shellcheck = {
          enable = true;
          files = "\\.(sh|bash)$|(^|/)\\.envrc$";
          types = [ ];
        };
        statix.enable = true;
        treefmt.enable = true;
        ty = {
          enable = true;
          package = pkgs.ty;
          # Resolve third-party imports against the project's Python environment.
          settings.python = lib.getExe (
            pkgs.python3.withPackages (ps: [
              ps.fonttools
              ps.rich
            ])
          );
        };
        "write-files" = {
          enable = true;
          package = config.files.writer.drv;
          entry = lib.getExe config.files.writer.drv;
          always_run = true;
          pass_filenames = false;
          after = [ "treefmt" ];
        };
      };
    };
}
