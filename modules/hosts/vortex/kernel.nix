{ inputs, ... }:
{
  hosts.vortex = {
    module =
      {
        pkgs,
        ...
      }:
      {
        imports = [ inputs.chaotic.nixosModules.default ];

        boot.kernelPackages = pkgs.linuxPackages_cachyos;
      };
  };
}
