{ inputs, ... }:
{
  profiles.pc = {
    homeModule =
      { ... }:
      {
        imports = [ inputs.hex.homeManagerModules.default ];

        programs.hex = {
          enable = true;
          autostart = true;
          installModel = true;
          shortcut = "control+space";
          settings = {
            paste_last_hotkey = "f10";
            "dictation_processing.default_mode".transformations = [ "lowercase" ];
          };
        };

        # Hex rejects modifier-only shortcuts on Linux; Hyprland can still
        # dispatch its portal shortcut from right Super without stealing the
        # left Super used by the desktop binds.
        desktop.binds = {
          "Super_R" = {
            hyprland.dsp.global = "anomaly.hex:dictation";
            niri.enable = false;
          };
          "F10" = {
            hyprland.dsp.global = "anomaly.hex:paste-last";
            niri.enable = false;
          };
        };

        persist.directories = [ ".local/share/hex" ];
      };
  };
}
