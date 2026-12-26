{
  profiles.pc.homeModule =
    { config, ... }:
    let
      trackers = "&tr=udp%3A%2F%2Ftracker.opentrackr.org%3A1337%2Fannounce&tr=http%3A%2F%2F95.107.48.115%3A80%2Fannounce&tr=http%3A%2F%2Fopen.acgnxtracker.com%3A80%2Fannounce&tr=http%3A%2F%2Ft.acg.rip%3A6699%2Fannounce&tr=http%3A%2F%2Ft.nyaatracker.com%3A80%2Fannounce&tr=http%3A%2F%2Ftracker.bt4g.com%3A2095%2Fannounce&tr=http%3A%2F%2Ftracker.files.fm%3A6969%2Fannounce&tr=http%3A%2F%2Ftracker.opentrackr.org%3A1337%2Fannounce&tr=http%3A%2F%2Fvps02.net.orel.ru%3A80%2Fannounce&tr=https%3A%2F%2F1337.abcvg.info%3A443%2Fannounce&tr=https%3A%2F%2Ftracker.nanoha.org%3A443%2Fannounce&tr=https%3A%2F%2Ftracker.sloppyta.co%3A443%2Fannounce&tr=udp%3A%2F%2F208.83.20.20%3A6969%2Fannounce&tr=udp%3A%2F%2F37.235.174.46%3A2710%2Fannounce&tr=udp%3A%2F%2F75.127.14.224%3A2710%2Fannounce&tr=udp%3A%2F%2Fexodus.desync.com%3A6969%2Fannounce&tr=udp%3A%2F%2Fexplodie.org%3A6969%2Fannounce&tr=udp%3A%2F%2Ffe.dealclub.de%3A6969%2Fannounce&tr=udp%3A%2F%2Fipv4.tracker.harry.lu%3A80%2Fannounce&tr=udp%3A%2F%2Fmovies.zsw.ca%3A6969%2Fannounce&tr=udp%3A%2F%2Fopen.demonii.com%3A1337%2Fannounce&tr=udp%3A%2F%2Fopen.stealth.si%3A80%2Fannounce&tr=udp%3A%2F%2Fp4p.arenabg.com%3A1337%2Fannounce&tr=udp%3A%2F%2Fpublic.tracker.vraphim.com%3A6969%2Fannounce&tr=udp%3A%2F%2Fretracker.lanta-net.ru%3A2710%2Fannounce&tr=udp%3A%2F%2Ftracker.0x.tf%3A6969%2Fannounce&tr=udp%3A%2F%2Ftracker.dler.org%3A6969%2Fannounce&tr=udp%3A%2F%2Ftracker.filemail.com%3A6969%2Fannounce&tr=udp%3A%2F%2Ftracker.moeking.me%3A6969%2Fannounce&tr=udp%3A%2F%2Ftracker.pomf.se%3A80%2Fannounce&tr=udp%3A%2F%2Ftracker.swateam.org.uk%3A2710%2Fannounce&tr=udp%3A%2F%2Ftracker.tiny-vps.com%3A6969%2Fannounce&tr=udp%3A%2F%2Ftracker.torrent.eu.org%3A451%2Fannounce";
      magnet =
        infoHash: so: "magnet:?xt=urn:btih:${infoHash}&dn=Minerva_Myrient&so=${toString so}${trackers}";
    in
    {
      programs.roms = {
        enable = true;
        systems = {
          nes = {
            group = "No-Intro";
            console = "Nintendo - Nintendo Entertainment System (Headered)";
            directory = "Nintendo - Nintendo Entertainment System";
          };

          n64 = {
            group = "No-Intro";
            console = "Nintendo - Nintendo 64 (BigEndian)";
            directory = "Nintendo - Nintendo 64";
          };

          gamecube = {
            group = "Redump";
            console = "Nintendo - GameCube - NKit RVZ [zstd-19-128k]";
            directory = "Nintendo - GameCube";
          };

          wii = {
            group = "Redump";
            console = "Nintendo - Wii - NKit RVZ [zstd-19-128k]";
            directory = "Nintendo - Wii";
            games = [
              {
                name = "Mario Kart Wii (USA) (En,Fr,Es).zip";
                magnet = magnet "ae3e64f1d5ff936fe5027a14216453101a0ddbfa" 1991;
                sha256 = "168a951d3cc691049f2b808bb57466f94f8a2b05be8ff0a4152f5d93f017a5cd";
              }
              {
                name = "New Super Mario Bros. Wii (USA) (En,Fr,Es) (Rev 2).zip";
                magnet = magnet "ae3e64f1d5ff936fe5027a14216453101a0ddbfa" 2374;
                sha256 = "d9bcfc35ca72d95ea5202fd87875c319fa21f1e0516f550b92e33b97a008daa7";
              }
              {
                name = "NBA 2K11 (USA) (En,Fr,Es).zip";
                magnet = magnet "ae3e64f1d5ff936fe5027a14216453101a0ddbfa" 2268;
                sha256 = "c9b54daac0c25ac9719777e2732279411a7e4e0113ed4086305d0ff9839fb59c";
              }
            ];
          };
        };
      };

      programs.dolphin-emu.gamesDirectories = [
        config.programs.roms.systems.gamecube.package
        config.programs.roms.systems.wii.package
      ];
    };
}
