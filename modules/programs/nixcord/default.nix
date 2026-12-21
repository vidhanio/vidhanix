{ inputs, ... }:
{
  profiles.pc = {
    homeModule =
      { config, ... }:
      {
        imports = [ inputs.nixcord.homeModules.default ];

        stylix.targets.nixcord.enable = false;

        programs.nixcord = {
          enable = true;
          discord.phoenix = {
            enable = true;
            clientMod = "sunbird";
          };
          config = {
            plugins.sunbird = {
              # keep-sorted start
              # keep-sorted end
            };
          };
        };
        desktop.binds = {
          "SUPER + d".app = {
            cmd = "discord-phoenix";
            focusAppId = "com.discord.libdiscord";
          };
        };
        desktop.workspaces.social.apps = [ "com.discord.libdiscord" ];

        xdg.autostart.entries = [
          "${config.programs.nixcord.finalPackage.phoenix}/share/applications/com.discord.libdiscord.desktop"
        ];

        persist.directories = [ ".local/share/discord-phoenix" ];
      };
  };
}
