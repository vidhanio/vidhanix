{ inputs, ... }:
{
  hosts.vortex = {
    module =
      { lib, pkgs, ... }:
      {
        imports = [ inputs.chaotic.nixosModules.default ];

        boot.kernelPackages = pkgs.linuxPackages_cachyos;

        chaotic.cachyos-eac.enable = true;
        specialisation.eac.configuration = {
          boot.kernelPackages = lib.mkForce pkgs.linuxPackages_cachyos-eac-bin;
          hardware.xpadneo.enable = lib.mkForce false;
        };
      };
  };
}
