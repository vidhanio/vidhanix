{ inputs, ... }:
{
  profiles.pc = {
    homeModule =
      { config, ... }:
      {
        imports = [ inputs.viz.homeModules.default ];

        programs.viz = {
          enable = true;

          settings.server.harnesses = {
            omp = {
              name = "Oh My Pi";
              command = "omp";
              args = [ "acp" ];
            };
            pi = {
              name = "Pi";
              command = "pi-acp";
            };
            dsh = {
              name = "DeepSeek Harness";
              command = "dsh";
              args = [
                "--profile"
                "acp"
              ];
            };
            claude = {
              name = "Claude Code";
              command = "claude-agent-acp";
            };
            codex = {
              name = "Codex";
              command = "codex-acp";
            };
            agy = {
              name = "Google Antigravity";
              command = "agy";
              args = [ "acp" ];
            };
            opencode = {
              name = "OpenCode";
              command = "opencode2";
              args = [ "acp" ];
              env.OPENCODE_API_KEY.file = config.sops.secrets.opencode.path;
            };
          };
        };

        persist.directories = [ ".local/state/viz" ];
      };
  };
}
