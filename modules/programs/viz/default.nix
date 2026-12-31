{ inputs, ... }:
{
  profiles.pc = {
    homeModule =
      {
        config,
        inputs',
        pkgs,
        ...
      }:
      let
        claudeAgentAcp = inputs'.llm-agents.packages.claude-agent-acp.override {
          claude-code = config.programs.claude-code.finalPackage;
        };
        claudeAgentAcpDeepseek = pkgs.symlinkJoin {
          name = "claude-agent-acp-deepseek";
          paths = [ claudeAgentAcp ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/claude-agent-acp \
              --set ANTHROPIC_BASE_URL "https://opencode.ai/zen/go" \
              --set ANTHROPIC_MODEL "deepseek-v4.1-flash" \
              --set ANTHROPIC_DEFAULT_OPUS_MODEL "deepseek-v4.1-flash" \
              --set ANTHROPIC_DEFAULT_SONNET_MODEL "deepseek-v4.1-flash" \
              --set ANTHROPIC_DEFAULT_HAIKU_MODEL "deepseek-v4.1-flash" \
              --set CLAUDE_CODE_SUBAGENT_MODEL "deepseek-v4.1-flash" \
              --set CLAUDE_CODE_SKIP_AUTH_LOGIN "1" \
              --set CLAUDE_CODE_ENTRYPOINT "sdk-ts"
          '';
        };
      in
      {
        imports = [ inputs.viz.homeModules.default ];

        sops.secrets.opencode = { };

        programs.viz = {
          enable = true;

          settings = {
            secrets.opencode = config.sops.secrets.opencode.path;

            usage."opencode-go".token = "opencode";

            harnesses = {
              claude = {
                name = "Claude Code";
                command = [ "claude-agent-acp" ];
                icon = "claude";
                idle_timeout = "1h";
              };
              claude-deepseek = {
                name = "Claude Code (DeepSeek)";
                command = [ "${claudeAgentAcpDeepseek}/bin/claude-agent-acp" ];
                icon = "deepseek";
                usage = [ "opencode-go" ];
                idle_timeout = "1h";
                env.ANTHROPIC_API_KEY.secret = "opencode";
              };
              codex = {
                name = "Codex";
                command = [ "codex-acp" ];
                icon = "openai";
                idle_timeout = "1h";
              };
              agy = {
                name = "Antigravity";
                command = [
                  "agy"
                  "acp"
                ];
                icon = "antigravity";
                idle_timeout = "1h";
              };
            };
          };
        };

        persist.directories = [ ".local/state/viz" ];
      };
  };
}
