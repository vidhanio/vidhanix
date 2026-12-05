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
                # Many agents share one key, so rate limits can last minutes. The
                # default (5 retries, 10 s cap) gives up after ~15 s and fails the
                # turn; retry a failed request patiently instead. "always" would
                # also retry auth and invalid-request errors, so stay "normal".
                retryPolicy = {
                  mode = "normal";
                  maxRetries = 30;
                  backoff = {
                    initialDelayMs = 2000;
                    maxDelayMs = 60000;
                    jitterRatio = 0.3;
                  };
                };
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
