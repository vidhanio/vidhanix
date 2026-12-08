{
  profiles.pc.module =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      systemd.services = lib.mkIf pkgs.stdenv.hostPlatform.isx86_64 (
        lib.mapAttrs' (
          name: user:
          lib.nameValuePair "home-manager-${name}" {
            # Merge settings into the persisted directory, not the mountpoint underneath.
            unitConfig.RequiresMountsFor = [ "${user.xdg.configHome}/millennium" ];
          }
        ) config.home-manager.users
      );
    };

  profiles.pc.homeModule =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      adwaita = pkgs.fetchFromGitHub {
        owner = "tkashkin";
        repo = "Adwaita-for-Steam";
        rev = "e119cbdcdec6cd868a9c4afa47e6a5d6d348f342";
        hash = "sha256-BflUVdtuAEDhtoEkF9w0JntaKVUNud3prxMGDST+Tkk=";
      };
    in
    lib.mkIf pkgs.stdenv.hostPlatform.isx86_64 {
      programs.millennium = {
        enable = true;
        # Millennium only injects dynamic theme colors when the manifest declares
        # `RootColors`; the marker file lets Stylix supply them via `themeColors`.
        themes.Adwaita =
          pkgs.runCommandLocal "adwaita-for-steam"
            {
              nativeBuildInputs = [ pkgs.jq ];
            }
            ''
              cp -r ${adwaita} $out
              chmod -R u+w $out
              jq '.RootColors = "millennium.css"' $out/skin.json > skin.json
              mv skin.json $out/skin.json
              printf ':root {}\n' > $out/millennium.css
            '';
        settings.themes = {
          activeTheme = "Adwaita";
          conditions.Adwaita = {
            "Color theme" = "Adwaita";
            "Color scheme" = if config.stylix.polarity == "dark" then "Dark" else "Light";
            "Accent color" = "Theme default";
            "Font" = "System";
          };
        };
      };

      persist.directories = [ ".config/millennium" ];
    };
}
