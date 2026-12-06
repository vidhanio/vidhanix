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
        imports = [ inputs.chaotic.nixosModules.default ];

        boot.kernelPackages = pkgs.linuxPackages_cachyos;

        persist.directories = [
          {
            directory = "/var/lib/sbctl";
            mode = "0700";
          }
        ];

        boot.loader.systemd-boot.extraInstallCommands = ''
          esp=${lib.escapeShellArg config.boot.loader.efi.efiSysMountPoint}
          install -Dm644 ${pkgs.systemd-boot-cachyos-signed}/systemd-bootx64.efi.signed "$esp/EFI/systemd/systemd-bootx64.efi"
          install -Dm644 ${pkgs.systemd-boot-cachyos-signed}/systemd-bootx64.efi.signed "$esp/EFI/BOOT/BOOTX64.EFI"
          install -Dm644 ${pkgs.systemd-boot-cachyos-signed}/systemd-bootx64.efi.signed "$esp/EFI/cachyos-eac/systemd-bootx64.efi"

          boot_dir="$esp/EFI/nixos"
          if [ -d /var/lib/sbctl/keys ]; then
            fallback="$esp/EFI/systemd/systemd-boot-fallbackx64.efi"
            if [ -f "$fallback" ]; then
              ${pkgs.sbctl}/bin/sbctl sign "$fallback"
            fi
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
          environment.systemPackages = [ pkgs.epic-games-launcher ];
        };
      };
  };
}
