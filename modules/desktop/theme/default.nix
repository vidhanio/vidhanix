{ lib, ... }:
{
  profiles.pc = {
    module.stylix = {
      enable = true;
      polarity = "dark";
      base16Scheme = ./theme.yaml;
    };

    homeModule = {
      options.stylix = {
        cornerRadius = lib.mkOption {
          type = lib.types.ints.unsigned;
          description = "Shared corner radius in logical pixels.";
        };
        borderThickness = lib.mkOption {
          type = lib.types.ints.unsigned;
          description = "Shared border thickness in logical pixels.";
        };
        padding = lib.mkOption {
          type = lib.types.ints.unsigned;
          description = "Shared interface padding in logical pixels.";
        };
      };
      config.stylix = {
        cornerRadius = 8;
        borderThickness = 2;
        padding = 8;
      };
    };
  };
}
