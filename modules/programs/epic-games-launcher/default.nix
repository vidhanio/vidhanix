{ inputs, ... }:
{
  hosts.vortex = {
    module =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        persist.directories = [
          {
            directory = "/var/lib/sbctl";
            mode = "0700";
          }
        ];

        boot.loader.systemd-boot.extraInstallCommands = ''
          boot_dir=${lib.escapeShellArg "${config.boot.loader.efi.efiSysMountPoint}/EFI/nixos"}
          if [ -d /var/lib/sbctl/keys ]; then
            shopt -s nullglob
            for kernel in "$boot_dir"/*-bzImage.efi; do
              if [[ $kernel == *cachyos-eac* ]]; then
                continue
              fi
              ${pkgs.sbctl}/bin/sbctl sign "$kernel"
            done
          fi
        '';

        chaotic.cachyos-eac.enable = true;

        specialisation.eac.configuration = {
          boot.kernelPackages = lib.mkForce pkgs.linuxPackages_cachyos-eac-bin;
          hardware.xpadneo.enable = lib.mkForce false;
          environment.systemPackages = [
            ((import inputs.nixpkgs-latest) {
              inherit (pkgs.stdenv.hostPlatform) system;
              config.allowUnfree = true;
            }).epic-games-launcher
          ];
        };
      };
    homeModule = {
      persist.directories = [ ".local/share/com.epicgames.eglv2" ];
    };
  };
}
