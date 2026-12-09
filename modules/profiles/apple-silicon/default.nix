{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit ((import ../../../flake.nix).nixConfig) extra-substituters extra-trusted-public-keys;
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
    module = {
      imports = [
        config.profiles.pc.module
        inputs.aurora.inputs.apple-silicon.nixosModules.default
        inputs.aurora.nixosModules.default
        inputs.aurora.nixosModules.installed
      ];

      # Aurora's module registers its cache unconditionally.
      nix.settings = {
        extra-substituters = lib.mkForce extra-substituters;
        extra-trusted-public-keys = lib.mkForce extra-trusted-public-keys;
      };

      hardware.asahi.overlay = null;
      hardware.asahi.peripheralFirmwareDirectory = null;
      nixpkgs = {
        config = lib.mkForce { };
        pkgs = lib.mkForce (
          import inputs.nixpkgs {
            system = "aarch64-linux";
            config.allowUnfree = true;
            overlays = [
              # Reuse the package paths built by Aurora's cache.
              (
                final: prev:
                lib.getAttrs (builtins.attrNames (
                  lib.composeManyExtensions auroraOverlays final prev
                )) auroraPackages
              )
            ];
          }
        );
      };

      # Aurora enables CONFIG_EFI_STUB but does not advertise it to NixOS.
      boot.kernelPatches = [
        {
          name = "efi-boot-stub";
          patch = null;
          features.efiBootStub = true;
        }
      ];

      aurora = {
        desktop = "minimal";
        openssh.startAtBoot = true;
        # Voyager starts the desktop without a password through greetd.
        sep.requirePasswordAfterBoot = false;
      };
      services.openssh.openFirewall = true;

      persist.directories = [
        {
          directory = "/var/lib/aurora-sep";
          mode = "0700";
        }
        "/var/lib/fprint"
        "/var/lib/aurora/fex/rootfs"
      ];
    };

    homeModule = {
      imports = [ config.profiles.pc.homeModule ];
      programs.hyprlock.settings.auth.fingerprint.enabled = true;
    };
  };
}
