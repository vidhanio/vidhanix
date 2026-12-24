{
  profiles.pc.homeModule =
    { pkgs, ... }:
    let
      tree-sitter-blood = pkgs.tree-sitter.buildGrammar {
        language = "blood";
        version = "0.1.0";
        src = pkgs.fetchFromGitHub {
          owner = "anomalyco";
          repo = "tree-sitter-blood";
          rev = "53868306130cb4039580b2d12bf9d57684f93ab8";
          hash = "sha256-5QUow1++wPsIuoDDuCIO/WQfLENPzgGqlgAFRE8BxIc=";
        };
        meta.homepage = "https://github.com/anomalyco/blood";
      };
    in
    {
      programs.nixvim = {
        filetype.extension.blood = "blood";

        autoCmd = [
          {
            event = [ "FileType" ];
            pattern = [ "blood" ];
            command = "setlocal commentstring=//\\ %s";
          }
        ];

        plugins.treesitter.grammarPackages = [
          tree-sitter-blood
        ];
      };
    };
}
