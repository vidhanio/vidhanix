{ mkTarget, config, ... }:
mkTarget {
  autoEnable = config.programs.ardia.enable;
  autoEnableExpr = "config.programs.ardia.enable";

  config = [
    { programs.ardia.settings.theme = "stylix"; }

    (
      { colors }:
      {
        programs.ardia.themes.stylix =
          let
            roles = with colors.withHashtag; {
              accent = base0D;
              formAccent = base0D;
              formAccentPressed = base0C;
              onAccent = base00;
              onPrimary = base00;
              mark = base0D;

              textPrimary = base05;
              textTab = base05;
              tabSelectedText = base05;
              textSecondary = base04;
              textTertiary = base03;
              placeholder = base03;
              icon = base05;
              iconDisabled = base03;
              chipText = base04;
              tooltipText = base05;

              card = base00;
              panel = base01;
              panelBorder = base02;
              divider = base02;
              ntpBarSolid = base01;
              ntpBarBorder = base02;
              popoverFill = base01;
              popoverBorder = base02;
              tooltipFill = base01;
              toastFill = base01;
              field = base00;
              fieldBorder = base02;
              chipBorder = base02;
              controlBorder = base02;

              tabSelected = base02;
              tabHover = base01;
              tabPressed = base03;
              rowSelected = base02;
              commandBarSelected = base02;
              commandBarHover = base01;
              selection = base02;
              urlPill = base01;

              destructive = base08;
              warning = base0A;
              success = base0B;
              done = base0E;
            };
          in
          {
            dark = roles;
            light = roles;
          };
      }
    )

    (
      { fonts }:
      {
        programs.ardia.themes.stylix.type = {
          family = fonts.sansSerif.name;
          mono = fonts.monospace.name;
        };
      }
    )
  ];
}
