{
  profiles.pc.module =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      svg = pkgs.replaceVars ./yuletide-hearth.svg (
        with config.lib.stylix.colors.withHashtag;
        {
          inherit
            base00
            base01
            base02
            base05
            base07
            base0A
            ;
        }
      );
    in
    {
      stylix.image = pkgs.runCommandLocal "yuletide-hearth.png" { } ''
        ${lib.getExe pkgs.librsvg} --width 3840 --height 2160 --output $out ${svg}
      '';
    };
}
