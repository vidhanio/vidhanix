{ inputs, ... }:
{
  profiles.pc = {
    homeModule =
      { config, ... }:
      {
        imports = [ inputs.viz.homeModules.default ];

        programs.viz = {
          enable = true;

          settings.harnesses = {
            omp = {
              name = "Oh My Pi";
              command = [
                "omp"
                "acp"
              ];
            };
            pi = {
              name = "Pi";
              command = [ "pi-acp" ];
            };
            dsh = {
              name = "DeepSeek Harness";
              command = [
                "dsh"
                "--profile"
                "acp"
              ];
            };
            claude = {
              name = "Claude Code";
              command = [ "claude-agent-acp" ];
              idle_timeout = "1h";
            };
            codex = {
              name = "Codex";
              command = [ "codex-acp" ];
              idle_timeout = "1h";
            };
            agy = {
              name = "Antigravity";
              command = [
                "agy"
                "acp"
              ];
              idle_timeout = "1h";
            };
            opencode = {
              name = "OpenCode";
              command = [
                "opencode2"
                "acp"
              ];
              env.OPENCODE_API_KEY.file = config.sops.secrets.opencode.path;
            };
          };
        };

        persist.directories = [ ".local/state/viz" ];
      };
  };
}
