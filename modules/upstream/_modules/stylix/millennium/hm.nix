{
  mkTarget,
  config,
  ...
}:
mkTarget {
  autoEnable = config.programs.millennium.enable && config.programs.millennium.themes ? Adwaita;
  autoEnableExpr = "config.programs.millennium.enable && config.programs.millennium.themes ? Adwaita";

  config =
    { colors, fonts }:
    let
      shade = "rgba(0, 0, 0, 0.07)";
      font = font: ''"${font.name}"'';
    in
    {
      programs.millennium.settings.themes.themeColors.Adwaita = with colors.withHashtag; {
        "--adw-accent-bg-light" = base0D;
        "--adw-accent-bg-dark" = base0D;
        "--adw-accent-fg" = base00;

        "--adw-destructive-bg-light" = base08;
        "--adw-destructive-bg-dark" = base08;
        "--adw-destructive-fg" = base00;

        "--adw-success-bg-light" = base0B;
        "--adw-success-bg-dark" = base0B;
        "--adw-success-fg" = base00;

        "--adw-warning-bg-light" = base0E;
        "--adw-warning-bg-dark" = base0E;
        "--adw-warning-fg" = base00;

        "--adw-error-bg-light" = base08;
        "--adw-error-bg-dark" = base08;
        "--adw-error-fg" = base00;

        "--adw-window-bg" = base00;
        "--adw-window-fg" = base05;

        "--adw-view-bg" = base00;
        "--adw-view-fg" = base05;

        "--adw-headerbar-bg" = base01;
        "--adw-headerbar-fg" = base05;
        "--adw-headerbar-backdrop" = base00;
        "--adw-headerbar-shade" = shade;
        "--adw-headerbar-darker-shade" = shade;

        "--adw-sidebar-bg" = base01;
        "--adw-sidebar-fg" = base05;
        "--adw-sidebar-backdrop" = base00;
        "--adw-sidebar-shade" = shade;

        "--adw-secondary-sidebar-bg" = base01;
        "--adw-secondary-sidebar-fg" = base05;
        "--adw-secondary-sidebar-backdrop" = base00;
        "--adw-secondary-sidebar-shade" = shade;

        "--adw-card-bg" = base01;
        "--adw-card-fg" = base05;
        "--adw-card-shade" = shade;

        "--adw-dialog-bg" = base01;
        "--adw-dialog-fg" = base05;

        "--adw-popover-bg" = base01;
        "--adw-popover-fg" = base05;
        "--adw-popover-shade" = shade;

        "--adw-thumbnail-bg" = base01;
        "--adw-thumbnail-fg" = base05;

        "--adw-shade" = shade;

        "--adw-banner" = base03;
        "--adw-user-offline" = base03;
        "--adw-user-online" = base0D;
        "--adw-user-ingame" = base0B;

        "--adw-text-font-primary" = font fonts.sansSerif;
        "--adw-text-font-monospace-primary" = font fonts.monospace;
      };
    };
}
