{
  profiles.pc = {
    homeModule =
      {
        config,
        lib,
        pkgs,
        inputs',
        ...
      }:
      let
        inherit (inputs'.llm-agents) packages;

        version = "2.1.354";
        claude-code =
          assert lib.assertMsg (lib.versionOlder packages.claude-code.version version)
            "llm-agents claude-code is now ${packages.claude-code.version}, remove the override";
          packages.claude-code.overrideAttrs {
            inherit version;
            src = pkgs.fetchurl {
              url = "https://storage.googleapis.com/claude-code-dist-86c565f3-f756-42ad-8dfa-d59b1c096819/claude-code-releases/${version}/${
                {
                  x86_64-linux = "linux-x64";
                  aarch64-linux = "linux-arm64";
                }
                .${pkgs.stdenv.hostPlatform.system}
              }/claude";
              hash =
                {
                  x86_64-linux = "sha256-kN5PMn45t1DZWS9cUlSzmPQ7XbxvqpHcaItwBpZu1+U=";
                  aarch64-linux = "sha256-VRk8OexR3RxGKbaXF3YfHOT/L6HxGfjZ2Z5aI8J1Ru8=";
                }
                .${pkgs.stdenv.hostPlatform.system};
            };
          };
      in
      {
        programs.claude-code = {
          enable = true;
          enableMcpIntegration = true;
          package = claude-code;
          context = config.agents.context;
          skills = config.agents.skills.finalPackage;
          settings = {
            permissions.defaultMode = "auto";
            attribution = {
              commit = "";
              pr = "";
              sessionUrl = false;
            };
            autoMemoryEnabled = false;
            feedbackSurveyRate = 0;
            spinnerTipsEnabled = false;
          };
        };

        home.packages = [
          (packages.claude-agent-acp.override { claude-code = config.programs.claude-code.finalPackage; })
        ];

        persist.directories = [ ".claude" ];
      };
  };
}
