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
            omp.command = [
              "omp"
              "acp"
            ];
            pi.command = [ "pi-acp" ];
            dsh.command = [
              "dsh"
              "--profile"
              "acp"
            ];
            claude.command = [ "claude-agent-acp" ];
            codex.command = [ "codex-acp" ];
            agy.command = [
              "agy"
              "acp"
            ];
            opencode = {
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
