{
  profiles.pc = {
    homeModule =
      {
        config,
        inputs',
        lib,
        ...
      }:
      let
        presets = config.agents.models.presets;
      in
      {
        sops.secrets.opencode = { };

        programs.opencode = {
          enable = true;
          enableMcpIntegration = true;
          package = inputs'.llm-agents.packages.opencode2;
          context = config.agents.context;

          settings = {
            model = "${presets.small.provider}/${presets.small.model}";
            autoupdate = false;
            providers = lib.mapAttrs (_: models: {
              models = lib.mapAttrs (_: model: {
                limit.context = model.context;
              }) models;
            }) config.agents.models.override;
          };

          tui = lib.mkForce { };
          cli.theme = {
            name = "stylix";
            mode = "system";
          };
        };

        persist.directories = [
          ".local/share/opencode"
          ".local/state/opencode"
        ];
      };
  };
}
