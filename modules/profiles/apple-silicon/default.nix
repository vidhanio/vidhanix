{
  config,
  inputs,
  lib,
  ...
}:
let
  auroraOverlays = [
    inputs.aurora.inputs.apple-silicon.overlays.default
    inputs.aurora.overlays.default
  ];
  auroraPackages = import inputs.aurora.inputs.nixpkgs {
    system = "aarch64-linux";
    config.problems.handlers."gtk+".broken = "warn";
    overlays = auroraOverlays;
  };
in
{
  profiles.apple-silicon = {
    module = { pkgs, ... }: {
      imports = [
        config.profiles.pc.module
        inputs.aurora.inputs.apple-silicon.nixosModules.default
        inputs.aurora.nixosModules.default
        inputs.aurora.nixosModules.installed
      ];

      hardware.asahi.overlay = null;
      hardware.asahi.peripheralFirmwareDirectory = null;
      nixpkgs = {
        config = lib.mkForce { };
        overlays = [
          # Reuse the package paths built by Aurora's cache.
          (
            final: prev:
            lib.getAttrs (builtins.attrNames (
              lib.composeManyExtensions auroraOverlays final prev
            )) auroraPackages
          )
        ];
      };

      # Stripping after installation removes the module signature Aurora requires.
      boot.kernelPackages = lib.mkForce (
        pkgs.linux-asahi.extend (_: prev: { xpadneo = prev.xpadneo.overrideAttrs { dontStrip = true; }; })
      );

      aurora = {
        desktop = "minimal";
        openssh.startAtBoot = true;
        # Voyager starts the desktop without a password through greetd.
        sep.requirePasswordAfterBoot = false;
      };

      persist.directories = [
        {
          directory = "/var/lib/aurora-sep";
          mode = "0700";
        }
        "/var/lib/fprint"
        "/var/lib/aurora/fex/rootfs"
        "/var/lib/aurora-stub"
      ];
    };

    homeModule = {
      imports = [ config.profiles.pc.homeModule ];
      programs.hyprlock.settings.auth.fingerprint.enabled = true;
    };
  };
}
