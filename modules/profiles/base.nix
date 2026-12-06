{ config, ... }:
{
  profiles.base = {
    module = {
      imports = [ config.flake.nixosModules.upstream ];
      i18n.defaultLocale = "en_CA.UTF-8";
    };
    homeModule.imports = [ config.flake.homeModules.upstream ];
  };
}
