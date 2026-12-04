{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.deepseek-harness;
  yaml = pkgs.formats.yaml { };
in
{
  options.programs.deepseek-harness = {
    enable = lib.mkEnableOption "DeepSeek Harness";

    package = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = null;
      description = "The `dsh` package to install. Set to `null` to install it elsewhere.";
    };

    context = lib.mkOption {
      type = lib.types.either lib.types.lines lib.types.path;
      default = "";
      description = ''
        User-global instructions for DeepSeek Harness.

        The value is either:
        - Inline content as a string
        - A path to a file containing the content

        The configured content is written to {file}`~/.dsh/AGENTS.md`.
      '';
    };

    patch = lib.mkOption {
      inherit (yaml) type;
      default = [ ];
      description = ''
        Cordis patch list written to {file}`~/.dsh/cordis.patch.yml`.

        The home patch is applied after the profile and its own
        {file}`cordis.patch.yml`, so rows here override the selected profile.
        It is deployment-owned and should not be edited by DSH.
      '';
    };

    patchFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = ''
        Path to a raw {file}`cordis.patch.yml` to symlink to
        {file}`~/.dsh/cordis.patch.yml`.

        Use this instead of {option}`programs.deepseek-harness.patch` when the
        patch needs YAML tags such as `!!js` that cannot be expressed in Nix.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.patchFile == null || cfg.patch == [ ];
        message = "programs.deepseek-harness.patch and .patchFile are mutually exclusive";
      }
      {
        assertion = cfg.patchFile != null || lib.isList cfg.patch;
        message = "programs.deepseek-harness.patch must be a list";
      }
    ];

    home = {
      packages = lib.mkIf (cfg.package != null) [ cfg.package ];

      file = {
        ".dsh/AGENTS.md" =
          if lib.isPath cfg.context then
            { source = cfg.context; }
          else
            lib.mkIf (cfg.context != "") { text = cfg.context; };

        ".dsh/cordis.patch.yml" = lib.mkIf (cfg.patchFile != null || cfg.patch != [ ]) (
          if cfg.patchFile != null then
            { source = cfg.patchFile; }
          else
            { source = yaml.generate "dsh-cordis.patch.yml" cfg.patch; }
        );
      };
    };
  };
}
