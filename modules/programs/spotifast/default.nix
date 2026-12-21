{
  profiles.pc = {
    homeModule =
      {
        config,
        osConfig,
        ...
      }:
      {
        programs.spotifast = {
          enable = true;
          settings = {
            device_name = osConfig.networking.hostName;
            web_client_id = "429622441b094d4f92367a58c033d77a";
            accent_from_art = false;
            player_bar_vis_click = false;
          };
        };

        desktop.binds."SUPER + s".app = {
          cmd = "spotifast";
          focusAppId = "spotifast";
        };
        desktop.workspaces.social.apps = [ "spotifast" ];

        xdg.autostart.entries = [
          "${config.programs.spotifast.package}/share/applications/spotifast.desktop"
        ];

        persist.directories = [
          ".local/state/spotifast"
        ];
      };
  };
}
