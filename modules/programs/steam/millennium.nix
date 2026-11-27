{
  profiles.pc.module =
    { config, lib, ... }:
    {
      systemd.services = lib.mapAttrs' (
        name: user:
        lib.nameValuePair "home-manager-${name}" {
          # Merge settings into the persisted directory, not the mountpoint underneath.
          unitConfig.RequiresMountsFor = [ "${user.xdg.configHome}/millennium" ];
        }
      ) config.home-manager.users;
    };

  profiles.pc.homeModule =
    { config, pkgs, ... }:
    {
      programs.millennium = {
        enable = true;
        themes.Adwaita = pkgs.fetchFromGitHub {
          owner = "tkashkin";
          repo = "Adwaita-for-Steam";
          rev = "e119cbdcdec6cd868a9c4afa47e6a5d6d348f342";
          hash = "sha256-BflUVdtuAEDhtoEkF9w0JntaKVUNud3prxMGDST+Tkk=";
        };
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
