{
  config,
  inputs,
  lib,
  ...
}:
{
  profiles.apple-silicon = {
    module = {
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
        pkgs = lib.mkForce (
          import inputs.nixpkgs {
            system = "aarch64-linux";
            config = {
              allowUnfree = true;
              problems.handlers."gtk+".broken = "warn";
            };
            overlays = [
              inputs.aurora.inputs.apple-silicon.overlays.default
              inputs.aurora.overlays.default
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
