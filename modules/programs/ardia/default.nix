{ inputs, ... }:
{
  profiles.pc.homeModule =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.programs.ardia;
      inherit (pkgs.stdenv.hostPlatform) system;

      stable = lib.importJSON "${inputs.ardia}/nix/stable.json";
      arm64 = lib.importJSON ./arm64.json;

      arm64Package =
        assert lib.assertMsg (
          arm64.version == stable.version
        ) "ardia: update modules/programs/ardia/arm64.json to ${stable.version}";
        (pkgs.callPackage "${inputs.ardia}/nix/package.nix" { release = stable; }).overrideAttrs (
          finalAttrs: prevAttrs: {
            src = pkgs.fetchurl {
              url = "https://github.com/ardia-browser/ardia/releases/download/v${finalAttrs.version}/Ardia-${finalAttrs.version}-linux-arm64.tar.xz";
              inherit (arm64) hash;
            };
            installPhase = builtins.replaceStrings [ "linux-x64" ] [ "linux-arm64" ] prevAttrs.installPhase;
            meta = prevAttrs.meta // {
              platforms = [ "aarch64-linux" ];
            };
          }
        );
    in
    {
      programs.ardia = {
        enable = true;
        package = inputs.ardia.packages.${system}.default or arm64Package;
      };

      agents.skills.skills.ardia = pkgs.runCommandLocal "ardia-skill" { } ''
        HOME=$TMPDIR ${cfg.package}/bin/ardia-cli skills install --target general --no-cua
        cp -r $TMPDIR/.agents/skills/ardia $out
        rm $out/.ardia-skill
      '';

      home.sessionVariables.BROWSER = "ardia";

      xdg.autostart.entries = lib.mkIf (cfg.finalPackage != null) [
        "${cfg.finalPackage}/share/applications/ardia.desktop"
      ];

      desktop = {
        binds."SUPER + b".app = {
          cmd = "ardia";
          focusAppId = "ardia";
        };
        binds."SUPER + SHIFT + b".app = "ardia";
        workspaces.work.apps = [ "ardia" ];
      };

      persist.directories = [ ".local/share/ardia-gpui" ];
    };
}
