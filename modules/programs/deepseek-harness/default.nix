{
  profiles.pc = {
    homeModule =
      {
        inputs',
        config,
        lib,
        ...
      }:
      let
        presets = config.agents.models.presets;
        modelOverrides = lib.mapAttrs (_: model: { contextWindow = model.context; }) (
          config.agents.models.override.opencode-go or { }
        );
      in
      {
        sops.secrets.opencode = { };

        sops.templates."dsh-env" = {
          content = "OPENCODE_API_KEY=${config.sops.placeholder.opencode}\n";
          path = "${config.home.homeDirectory}/.dsh/.env";
          mode = "0400";
        };

        assertions = [
          {
            assertion = presets.small.provider == "opencode-go";
            message = "programs.deepseek-harness expects agents.models.presets.small.provider to be opencode-go";
          }
        ];

        programs.deepseek-harness = {
          enable = true;
          package = inputs'.llm-agents.packages.dsh;
          context = config.agents.context;
          patch = [
            {
              id = "llm-pi-ai";
              config.providers.opencode-go = {
                apiKeyEnv = "OPENCODE_API_KEY";
                inherit modelOverrides;
              };
            }

            {
              insert = [
                {
                  id = "optional-session-search";
                  name = "cordis:group";
                  group = true;
                  isolate.sessionQuery = true;
                  config = [
                    {
                      id = "optional-session-query-sqlite";
                      name = "@deepseek-ai/dsh-session-query-sqlite";
                      config = {
                        path = ":memory:";
                        openAt = "first-search";
                      };
                    }
                    {
                      id = "optional-tool-session-query";
                      name = "@deepseek-ai/dsh-tool-session-query";
                    }
                  ];
                }
              ];
            }

            {
              id = "acp";
              config = {
                provider = presets.small.provider;
                model = presets.small.model;
              };
            }
          ];
        };

        persist.directories = [ ".dsh" ];
      };
  };
}
