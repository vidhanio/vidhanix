{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.ardia;
  jsonFormat = pkgs.formats.json { };
  chromeWebStoreUpdateUrl = "https://clients2.google.com/service/update2/crx";

  configDir = "${config.xdg.configHome}/ardia/config";
  userDataDir = "${config.xdg.dataHome}/ardia-gpui/Chromium";

  extensionType = lib.types.submodule {
    options = {
      id = lib.mkOption {
        type = lib.types.strMatching "[a-zA-Z]{32}";
        description = ''
          The extension's ID from the Chrome Web Store url or the unpacked crx.
        '';
      };

      updateUrl = lib.mkOption {
        type = lib.types.str;
        default = chromeWebStoreUpdateUrl;
        description = ''
          URL of the extension's update manifest XML file.
        '';
      };

      crxPath = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = ''
          Path to the extension's crx file.
        '';
      };

      version = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = ''
          The extension's version, required for local installation.
        '';
      };
    };
  };

  extensionJson = ext: {
    name = "${userDataDir}/External Extensions/${ext.id}.json";
    value.text = builtins.toJSON (
      if ext.crxPath != null then
        {
          external_crx = ext.crxPath;
          external_version = ext.version;
        }
      else
        {
          external_update_url = ext.updateUrl;
        }
    );
  };

  dictionary = pkg: {
    name = "${userDataDir}/Dictionaries/${pkg.passthru.dictFileName}";
    value.source = pkg;
  };

  theme = name: value: {
    name = "${configDir}/themes/${name}.json";
    value.source =
      if builtins.isAttrs value then jsonFormat.generate "ardia-theme-${name}.json" value else value;
  };

  nativeMessagingHostsJoined = pkgs.symlinkJoin {
    name = "ardia-native-messaging-hosts";
    paths = lib.unique cfg.nativeMessagingHosts;
  };
in
{
  options.programs.ardia = {
    enable = lib.mkEnableOption "Ardia";

    package = lib.mkPackageOption pkgs "ardia" {
      nullable = true;
      default = null;
    };

    finalPackage = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      readOnly = true;
      description = ''
        Resulting customized Ardia package.

        This includes any Home Manager customizations such as
        `commandLineArgs`, and can be referenced from other Home Manager
        options through `config.programs.ardia.finalPackage`.
      '';
    };

    commandLineArgs = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [
        "--enable-logging=stderr"
        "--ignore-gpu-blocklist"
      ];
      description = ''
        List of command-line arguments to be passed to Ardia.

        These are prepended to every invocation of {command}`ardia`, so use
        {command}`ardia-cli` for subcommands such as {command}`ardia config`.

        For a list of common switches, see
        [Chrome switches](https://chromium.googlesource.com/chromium/src/+/refs/heads/main/chrome/common/chrome_switches.cc).
      '';
    };

    settings = lib.mkOption {
      inherit (jsonFormat) type;
      default = { };
      example = lib.literalExpression ''
        {
          theme = "nord";
          settings = {
            tabLayout = "top";
            selectedTabGlow = "soft";
            shortcuts = {
              newTab = "cmd+shift+n";
              reopenClosedTab = "";
            };
          };
        }
      '';
      description = ''
        Configuration written to {file}`$XDG_CONFIG_HOME/ardia/config/config.json`.

        See <https://ardia.dev/docs/config> for the available options, or run
        {command}`ardia-cli config list`.
      '';
    };

    themes = lib.mkOption {
      type = lib.types.attrsOf (lib.types.either lib.types.path jsonFormat.type);
      default = { };
      example = lib.literalExpression ''
        {
          nord = {
            dark = {
              accent = "#88C0D0";
              panel = "#2E3440";
              textPrimary = "#ECEFF4";
            };
            light.accent = "#5E81AC";
          };
          dusk = ./dusk.json;
        }
      '';
      description = ''
        Themes written to {file}`$XDG_CONFIG_HOME/ardia/config/themes/<name>.json`.
        Each value is either a theme expressed in Nix or a path to a theme file.

        Select a theme with {option}`programs.ardia.settings.theme`. See
        <https://ardia.dev/docs/config#themes> for the theme format.
      '';
    };

    hooks = lib.mkOption {
      type = lib.types.listOf jsonFormat.type;
      default = [ ];
      example = lib.literalExpression ''
        [
          {
            name = "old-reddit";
            on = "tab.opening";
            rewrite = [
              {
                match = "https://www.reddit.com/*";
                to = "https://old.reddit.com{path}{query}";
              }
            ];
          }
        ]
      '';
      description = ''
        Automation hooks written to {file}`$XDG_CONFIG_HOME/ardia/config/hooks.json`.

        See <https://ardia.dev/docs/config#hooks> for the hook format.
      '';
    };

    dictionaries = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      example = lib.literalExpression ''
        [
          pkgs.hunspellDictsChromium.en_US
        ]
      '';
      description = "List of Ardia dictionaries to install.";
    };

    nativeMessagingHosts = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      example = lib.literalExpression ''
        [
          pkgs.keepassxc
        ]
      '';
      description = "List of Ardia native messaging hosts to install.";
    };

    extensions = lib.mkOption {
      type = lib.types.listOf (lib.types.coercedTo lib.types.str (v: { id = v; }) extensionType);
      default = [ ];
      example = lib.literalExpression ''
        [
          { id = "aeblfdkhhhdcdjpifhhbdiojplfjncoa"; } # 1password
          {
            id = "aaaaaaaaaabbbbbbbbbbcccccccccc";
            crxPath = "/home/share/extension.crx";
            version = "1.0";
          }
        ]
      '';
      description = ''
        List of Ardia extensions to install.
        To find the extension ID, check its URL on the
        [Chrome Web Store](https://chrome.google.com/webstore/category/extensions).

        To install extensions outside of the Chrome Web Store set
        `updateUrl` or `crxPath` and `version` as explained in the
        [Chrome
        documentation](https://developer.chrome.com/docs/extensions/mv2/external_extensions).
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      (lib.hm.assertions.assertPlatform "programs.ardia" pkgs lib.platforms.linux)
      {
        assertion = !(cfg.package == null && cfg.commandLineArgs != [ ]);
        message = "Cannot set `commandLineArgs` when `package` is null for Ardia.";
      }
    ]
    ++ map (ext: {
      assertion = ext.crxPath != null -> ext.version != null;
      message = "Ardia extension `${ext.id}` sets `crxPath` without `version`.";
    }) cfg.extensions;

    programs.ardia.finalPackage =
      if cfg.package == null then
        null
      else if cfg.commandLineArgs != [ ] then
        pkgs.symlinkJoin {
          inherit (cfg.package) pname version meta;
          paths = [ cfg.package ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/ardia \
              ${lib.concatMapStringsSep " " (arg: "--add-flags ${lib.escapeShellArg arg}") cfg.commandLineArgs}

            for desktop in $out/share/applications/*.desktop; do
              target=$(readlink -f "$desktop")
              rm "$desktop"
              substitute "$target" "$desktop" \
                --replace-fail ${cfg.package}/bin/ardia $out/bin/ardia
            done
          '';
        }
      else
        cfg.package;

    home.packages = lib.mkIf (cfg.finalPackage != null) [ cfg.finalPackage ];

    home.file =
      lib.listToAttrs (map extensionJson cfg.extensions)
      // lib.listToAttrs (map dictionary cfg.dictionaries)
      // lib.mapAttrs' theme cfg.themes
      // {
        "${configDir}/config.json" = lib.mkIf (cfg.settings != { }) {
          source = jsonFormat.generate "ardia-config.json" cfg.settings;
        };

        "${configDir}/hooks.json" = lib.mkIf (cfg.hooks != [ ]) {
          source = jsonFormat.generate "ardia-hooks.json" { inherit (cfg) hooks; };
        };

        "${userDataDir}/NativeMessagingHosts" = lib.mkIf (cfg.nativeMessagingHosts != [ ]) {
          source = "${nativeMessagingHostsJoined}/etc/chromium/native-messaging-hosts";
          recursive = true;
        };
      };
  };
}
