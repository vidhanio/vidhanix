{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.roms;

  # rqbit drops peers whose bitfield exceeds its 32 KiB read buffer; large
  # collection torrents such as Wii exceed that.
  rqbit = pkgs.rqbit.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace crates/librqbit/src/read_buf.rs \
        --replace-fail 'const BUFLEN: usize = 0x8000; // 32kb' 'const BUFLEN: usize = 0x100000; // 1 MiB' \
        --replace-fail 'buf: Box<[u8; BUFLEN]>,' 'buf: Box<[u8]>,' \
        --replace-fail 'buf: Box::new([0u8; BUFLEN]),' 'buf: vec![0u8; BUFLEN].into_boxed_slice(),' \
        --replace-fail 'let mut new = [0u8; BUFLEN];' 'let mut new = vec![0u8; BUFLEN];' \
        --replace-fail '*self.buf = new;' 'self.buf = new.into_boxed_slice();'
    '';
  });

  fetchtorrent = pkgs.fetchtorrent.override { inherit rqbit; };

  gameType = lib.types.submodule {
    options = {
      name = lib.mkOption {
        type = lib.types.str;
        example = "Mario Kart Wii (USA) (En,Fr,Es).zip";
        description = ''
          Filename of the ROM archive in the MiNERVA torrent, including its
          extension.
        '';
      };

      magnet = lib.mkOption {
        type = lib.types.str;
        example = "magnet:?xt=urn:btih:...&dn=Minerva_Myrient&so=1991";
        description = ''
          Magnet link from the ROM's MiNERVA page.

          It must include MiNERVA's `so` (select-only) parameter. Fetches use
          the rqbit backend because Transmission does not support it.
        '';
      };

      sha256 = lib.mkOption {
        type = lib.types.str;
        example = "168a951d3cc691049f2b808bb57466f94f8a2b05be8ff0a4152f5d93f017a5cd";
        description = "Base16 SHA-256 hash of the ROM archive as listed on its MiNERVA page.";
      };
    };
  };

  fetchGame =
    { group, console }:
    game:
    fetchtorrent {
      inherit (game) name;
      url = game.magnet;
      hash = "sha256:${game.sha256}";
      backend = "rqbit";
      flatten = true;
      recursiveHash = false;
      postFetch = ''
        set -euo pipefail
        gamePath=${lib.escapeShellArg "${group}/${console}/${game.name}"}
        selected="$out/$gamePath"
        test -f "$selected"
        mv "$selected" selected
        rm -rf "$out"
        mv selected "$out"
      '';
    };

  systemType = lib.types.submodule (
    { name, config, ... }:
    {
      options = {
        group = lib.mkOption {
          type = lib.types.str;
          example = "Redump";
          description = "MiNERVA archive group containing this system.";
        };

        console = lib.mkOption {
          type = lib.types.str;
          example = "Nintendo - GameCube - NKit RVZ [zstd-19-128k]";
          description = ''
            Console directory name in the MiNERVA archive, as shown in the
            archive URL.
          '';
        };

        directory = lib.mkOption {
          type = lib.types.str;
          default = name;
          description = ''
            Directory under {option}`programs.roms.directory` for this
            system's extracted ROMs.
          '';
        };

        games = lib.mkOption {
          type = lib.types.listOf gameType;
          default = [ ];
          description = "ROMs to fetch for this system.";
        };

        package = lib.mkOption {
          type = lib.types.package;
          readOnly = true;
          description = ''
            Directory containing the extracted ROMs for this system.
          '';
          default = pkgs.runCommandLocal "roms-${name}" { nativeBuildInputs = [ pkgs.unzip ]; } ''
            mkdir -p "$out"
            ${lib.concatMapStringsSep "\n" (
              game:
              "unzip -oq ${lib.escapeShellArg (fetchGame { inherit (config) group console; } game)} -d \"$out\""
            ) config.games}
          '';
        };
      };
    }
  );
in
{
  options.programs.roms = {
    enable = lib.mkEnableOption "video game ROMs fetched from MiNERVA Archive";

    directory = lib.mkOption {
      type = lib.types.str;
      default = "Games/ROMs";
      description = ''
        Directory, relative to the home directory, to store the extracted
        ROMs.
      '';
    };

    systems = lib.mkOption {
      type = lib.types.attrsOf systemType;
      default = { };
      description = "Emulated systems whose ROMs to manage.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      readOnly = true;
      description = ''
        Directory containing a subdirectory for each configured system with
        fetched ROMs.
      '';
      default = pkgs.linkFarm "roms" (
        lib.mapAttrsToList (_: system: {
          name = system.directory;
          path = system.package;
        }) (lib.filterAttrs (_: system: system.games != [ ]) cfg.systems)
      );
    };
  };

  config = lib.mkIf cfg.enable {
    home.file.${cfg.directory}.source = cfg.package;
  };
}
