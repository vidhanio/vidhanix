{ inputs, ... }:
{
  profiles.pc.homeModule =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      inherit (osConfig.hardware.monitors.main) mode scale;
    in
    {
      imports = [ inputs.meowland.homeModules.default ];

      programs.meowland.enable = true;
      services.meowland = {
        enable = true;
        settings.output = {
          inherit (mode) width height;
          inherit scale;
          refresh_rate = mode.refreshRateInt;
        };
      };

      programs.nushell.extraConfig = lib.mkAfter ''
        let __meowland_previous_completer = ($env.config.completions.external.completer? | default null)

        let __meowland_completer = {|place|
            let spans = $place.command
            let head = ((($spans | first) | default "") | path basename)
            if $head == "meowland" {
                let words = if ($spans | length) <= 1 { [""] } else { $spans | skip 1 }
                let result = (with-env { COMPLETE: "fish" } { ^${lib.getExe config.programs.meowland.package} -- meowland ...$words } | complete)
                if $result.exit_code == 0 {
                    $result.stdout
                    | lines
                    | where {|line| $line != "" }
                    | each {|line|
                        let fields = ($line | split row "\t")
                        { value: ($fields | first), description: ($fields | get -o 1 | default "") }
                    }
                } else {
                    []
                }
            } else if $__meowland_previous_completer != null {
                do $__meowland_previous_completer $place
            } else {
                null
            }
        }

        $env.config.completions.external.completer = $__meowland_completer
      '';

      home.packages = [
        (pkgs.writeShellApplication {
          name = "meowser";
          runtimeInputs = [ pkgs.coreutils ];
          text = ''
            if [[ $# -ne 1 || -z $1 ]]; then
              echo "Usage: meowser <url>" >&2
              exit 1
            fi

            main="''${XDG_DATA_HOME:-$HOME/.local/share}/ardia-gpui/Chromium"
            cache="''${XDG_CACHE_HOME:-$HOME/.cache}/meowser"

            mkdir -p -- "$cache"

            profile=$(mktemp -d "$cache/profile.XXXXXXXXXX")
            trap 'rm -rf -- "$profile"' EXIT
            trap 'exit 130' INT
            trap 'exit 143' TERM

            if [[ -d "$main" ]]; then
              mkdir -- "$profile/Chromium"
              cp -a --reflink=auto -- "$main/." "$profile/Chromium/"
              rm -f -- \
                "$profile/Chromium/SingletonLock" \
                "$profile/Chromium/SingletonSocket" \
                "$profile/Chromium/SingletonCookie"
            fi

            ${lib.getExe config.programs.meowland.package} launch --no-follow \
              ${lib.getExe' pkgs.coreutils "env"} "ARDIA_DATA_DIR=$profile" ${lib.getExe config.programs.ardia.finalPackage} "$1"
          '';
        })
      ];
    };
}
