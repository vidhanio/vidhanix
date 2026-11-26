{ lib, ... }:
{
  profiles.pc.homeModule =
    {
      config,
      pkgs,
      self',
      ...
    }:
    let
      stylixColors = config.lib.stylix.colors;
      rgbChannels =
        name:
        "${stylixColors."${name}-rgb-r"} ${stylixColors."${name}-rgb-g"} ${stylixColors."${name}-rgb-b"}";
      rgb = name: alpha: "${rgbChannels name} ${toString alpha}";
      opaque = name: rgb name 255;

      qualityColors = {
        Normal = opaque "base02";
        Unique = opaque "base0A";
        Vintage = opaque "base0D";
        Genuine = opaque "base0B";
        Strange = opaque "base09";
        Unusual = opaque "base0E";
        Haunted = opaque "base0C";
        Collectors = opaque "base08";
        Developer = opaque "base0E";
        Community = opaque "base0B";
        SelfMade = opaque "base0B";
        Customized = opaque "base0D";
        Completed = opaque "base0E";
        PaintkitWeapon = opaque "base05";

        GradedWeaponDefault = opaque "base04";
        CivilianGrade = opaque "base06";
        FreelanceGrade = opaque "base0C";
        MercenaryGrade = opaque "base0D";
        CommandoGrade = opaque "base0E";
        AssassinGrade = opaque "base0E";
        EliteGrade = opaque "base08";
      };

      themeColors = {
        Crosshair = opaque "base05";
        Crosshair_Shadow = opaque "base00";
        Crosshair_Pulse = opaque "base08";

        HitMarker = opaque "base08";

        Health_Numbers = opaque "base05";

        Shadow = rgb "base00" 175;

        Buffed_Health = opaque "base0C";
        Buffed_Health_Pulse = opaque "base0D";

        Low_Health = opaque "base08";
        Low_Health_Pulse = opaque "base09";

        Ammo_In_Clip = opaque "base05";
        Ammo_In_Reserve = opaque "base05";
        Ammo_No_Clip = opaque "base05";

        Low_Ammo_In_Clip = opaque "base08";
        Low_Ammo_In_Clip_Pulse = opaque "base09";
        Low_Ammo_In_Reserve = opaque "base08";
        Low_Ammo_In_Reserve_Pulse = opaque "base09";
        Low_Ammo_No_Clip = opaque "base08";
        Low_Ammo_No_Clip_Pulse = opaque "base09";

        Full_Ubercharge = opaque "base0C";
        Full_Ubercharge_Pulse = opaque "base0D";

        Heal_Numbers = opaque "base0B";
        Last_Damage_Done = opaque "base05";

        Health_Gained = opaque "base0B";
        Health_Lost = opaque "base08";

        Red = opaque "base08";
        Blue = opaque "base0D";
        Green = opaque "base0B";

        Main_Theme = opaque "base0D";
        White = opaque "base06";
        White_Dark = opaque "base05";
        White_Gray = opaque "base04";
        Gray_Light = opaque "base03";
        Gray_Medium = opaque "base03";
        Gray_Dark = opaque "base02";
        Gray_Darker = opaque "base01";
        Gray_Darkest = opaque "base01";
        Black_Light = opaque "base00";
        Black_Dark = opaque "base00";
        Black = opaque "base00";
        TransparentBlack = rgb "base00" 150;
        TransparentLightBlack = rgb "base00" 100;
      }
      // qualityColors
      // lib.mapAttrs' (name: value: lib.nameValuePair "${name}_Hover" value) qualityColors
      // {
        Normal_Hover = opaque "base03";
      };

      sourceColors = {
        Main_Theme = opaque "base0D";

        DarkBG = opaque "base00";
        DarkBGInactive = rgb "base00" 125;
        LightBG = opaque "base02";
        LightBGInactive = rgb "base02" 125;

        White = opaque "base06";
        Black = opaque "base00";
        OffWhite = opaque "base05";
        DullWhite = opaque "base04";
        ControlBlack = opaque "base02";

        "Border.DarkSolid" = opaque "base00";
        "FrameTitleButton.FgColor" = rgb "base05" 196;
        "FrameTitleBar.DisabledTextColor" = rgb "base06" 192;
      };

      hypnotizehud = self'.packages.hypnotizehud.override {
        colors = themeColors;
        inherit sourceColors;
        fontFamily = "${config.stylix.fonts.sansSerif.name} ExtraBold";
        chat = {
          background = rgb "base00" 200;
        };
        pauseMenuBackground = "transparent";
        mainMenuBackground = pkgs.runCommandLocal "background.vtf" { } ''
          ${lib.getExe pkgs.python3} ${./solid-vtf.py} ${
            lib.concatMapStringsSep " " (channel: stylixColors."base01-rgb-${channel}") [
              "r"
              "g"
              "b"
            ]
          } "$out"
        '';
        loadingTextColor = rgbChannels "base05";
      };

      fetchGameBananaFile =
        {
          id,
          hash,
          name,
          path,
        }:
        pkgs.runCommandLocal (baseNameOf path)
          {
            nativeBuildInputs = [ pkgs.libarchive ];
          }
          ''
            bsdtar -xOf ${
              pkgs.fetchurl {
                inherit name hash;
                url = "https://gamebanana.com/dl/${id}";
              }
            } ${path} > "$out"
          '';

      trWalkway = fetchGameBananaFile {
        id = "329543";
        name = "tr_walkway_rc2.rar";
        hash = "sha256-k145fwdSqyXoNrR/8gTlFPA9SxjrIrVUBi1j9XlHt5w=";
        path = "tr_walkway_rc2.bsp";
      };

      trRocketShooting = fetchGameBananaFile {
        id = "338360";
        name = "tr_rocket_shooting2.zip";
        hash = "sha256-X4/VbO9H+FFmq4NXFgbs3y2EQUk3aFi0RUXR1Jk7baM=";
        path = "tr_rocket_shooting2/tr_rocket_shooting2.bsp";
      };
    in
    {
      programs.steam.config = lib.mkIf pkgs.stdenv.hostPlatform.isx86_64 {
        apps."440" = {
          name = "Team Fortress 2";
          args = [
            "-novid"
            "-nohltv"
            "-particles"
            "1"
            "-nostartupsound"
            "-fullscreen"
          ];

          files.game = {
            place = {
              "tf/custom/hypnotizehud".source = hypnotizehud;
              "tf/custom/loadouts.vpk".source = ./assets/loadouts.vpk;
              "tf/custom/mastercomfig-base.vpk".source =
                "${self'.packages.mastercomfig}/presets/mastercomfig-base.vpk";
              "tf/custom/tf/cfg/app/stylix.cfg".text = ''
                hud_combattext 1
                hud_combattext_red ${stylixColors."base05-rgb-r"}
                hud_combattext_green ${stylixColors."base05-rgb-g"}
                hud_combattext_blue ${stylixColors."base05-rgb-b"}

                cl_crosshair_red ${stylixColors."base0B-rgb-r"}
                cl_crosshair_green ${stylixColors."base0B-rgb-g"}
                cl_crosshair_blue ${stylixColors."base0B-rgb-b"}
              '';
              "tf/custom/tf/cfg/app/setup_hook.cfg".source = ./assets/tf/cfg/app/setup_hook.cfg;
              "tf/custom/tf/cfg/jump.cfg".source = ./assets/tf/cfg/jump.cfg;
              "tf/custom/tf/cfg/overrides".source = ./assets/tf/cfg/overrides;
              "tf/custom/tf/maps/tr_rocket_shooting2.bsp".source = trRocketShooting;
              "tf/custom/tf/maps/tr_walkway_rc2.bsp".source = trWalkway;
              "tf/custom/tf/scripts".source = ./assets/tf/scripts;
              "tf/custom/tf/sound/ui".source = ./assets/tf/sound/ui;
            };
          };
        };
      };
    };
}
