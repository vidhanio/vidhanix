let
  pkg =
    {
      lib,
      fetchFromGitHub,
      buildBloodPackage,
      blood-src,
      blood-ui,
      cairo,
      ffmpeg_8,
      fontconfig,
      freetype,
      fribidi,
      harfbuzz,
      icu,
      libexif,
      libGL,
      libGLU,
      libpng,
      makeWrapper,
      installAgentSkills,
      nix-update-script,
      shaderc,
      zlib,
    }:
    let
      version = "0.1.1";
    in
    buildBloodPackage {
      pname = "bloodshot";
      inherit version;
      entry = "bloodshot.cli.main";
      binName = "bloodshot";
      toolchain = "0.0.23";
      allowOldToolchain = true;
      extraBuildFlags = [ "--frozen" ];
      # Upstream tests need a GPU, system fonts and external media tools.
      doCheck = false;
      env.NIX_CFLAGS_COMPILE = "-Wno-deprecated-builtins";

      src = fetchFromGitHub {
        owner = "anomalyco";
        repo = "bloodshot";
        tag = "v${version}";
        hash = "sha256-kEaZ1t0e1G0Hk7ZvgYYtmVfSoXPeXKmD9dZZEpfnPsg=";
      };

      postPatch = ''
        mkdir -p pkg
        for d in abi ui audio color timeline noise math materials motion; do
          cp -r --no-preserve=mode ${blood-src}/pkg/$d pkg/$d
        done
        chmod -R u+w pkg
        find pkg -type d -name tests -prune -exec rm -rf {} +
        find pkg -type f -name '*_tests.blood' -delete
        rm -rf pkg/abi/export_tests pkg/math/tex \
          pkg/ui/android pkg/ui/app pkg/ui/desktop pkg/ui/examples \
          pkg/ui/inbox pkg/ui/ios pkg/ui/terminal pkg/ui/web
        while IFS= read -r manifest; do
          awk '
            {
              t = $0; sub(/^[[:space:]]+/, "", t)
              if (index(t, "Batch { name: \"tests\"") == 1) next
              if (index(t, "test_deps:") == 1) next
              line = $0
              gsub(/"[^"]*_tests\.blood",?[[:space:]]*/, "", line)
              gsub(/,[[:space:]]*\]/, "]", line)
              gsub(/,[[:space:]]*exclude:[[:space:]]*\[[[:space:]]*\]/, "", line)
              print line
            }
          ' "$manifest" > "$manifest.tmp"
          mv -f "$manifest.tmp" "$manifest"
        done < <(find pkg -name package.blood | sort)
        substituteInPlace src/cli/bloodshot.blood \
          --replace-fail 'BLOODSHOT_VERSION: str = "0.0.0-local"' 'BLOODSHOT_VERSION: str = "${version}"' \
          --replace-fail 'BLOODSHOT_CHANNEL: str = "dev"' 'BLOODSHOT_CHANNEL: str = "stable"'
      '';

      preBuild = ''
        blood load .
      '';

      postBuild = ''
        mkdir -p "$TMPDIR/blood-out/libexec"
        blood build bloodshot.project_render.main --release --emit exe --frozen -o "$TMPDIR/blood-out/libexec/bloodshot-project-render"
      '';

      buildInputs = [
        blood-ui
        cairo
        ffmpeg_8
        fontconfig
        freetype
        fribidi
        harfbuzz
        icu
        libexif
        libGL
        libGLU
        libpng
        zlib
      ];

      nativeBuildInputs = [
        installAgentSkills
        makeWrapper
      ];

      dontInstallAgentSkills = true;

      postInstall = ''
        installSkill skills/bloodshot
        install -Dm0755 "$TMPDIR/blood-out/libexec/bloodshot-project-render" "$out/libexec/bloodshot-project-render"
        wrapProgram "$out/libexec/bloodshot-project-render" \
          --prefix PATH : ${
            lib.makeBinPath [
              (lib.getBin ffmpeg_8)
              (lib.getBin fontconfig)
              (lib.getBin shaderc)
            ]
          }
        wrapProgram "$out/bin/bloodshot" \
          --set-default BLOODSHOT_PROJECT_RENDER "$out/libexec/bloodshot-project-render" \
          --prefix PATH : ${
            lib.makeBinPath [
              (lib.getBin ffmpeg_8)
              (lib.getBin fontconfig)
              (lib.getBin shaderc)
            ]
          }
      '';

      doInstallCheck = true;
      installCheckPhase = ''
        runHook preInstallCheck
        test "$("$out/bin/bloodshot" --version)" = "bloodshot ${version}"
        "$out/libexec/bloodshot-project-render" --help >/dev/null
        test -f "$out/share/skills/bloodshot/bloodshot/SKILL.md"
        runHook postInstallCheck
      '';

      passthru.updateScript = nix-update-script { };

      meta = {
        description = "Code-first GPU motion graphics and film studio written in Blood";
        homepage = "https://github.com/anomalyco/bloodshot";
        changelog = "https://github.com/anomalyco/bloodshot/releases/tag/v${version}";
        license = lib.licenses.mit;
        platforms = lib.platforms.linux;
      };
    };
in
{ inputs, ... }:
{
  perSystem =
    {
      lib,
      pkgs,
      system,
      ...
    }:
    lib.optionalAttrs
      (builtins.elem system [
        "x86_64-linux"
        "aarch64-linux"
      ])
      {
        packages.bloodshot = pkgs.callPackage pkg {
          inherit (inputs.blood-nix.lib.${system}) buildBloodPackage;
          blood-src = inputs.blood-nix.legacyPackages.${system}.blood_0_0_23.source;
          blood-ui = inputs.blood-nix.packages.${system}.blood-ui;
        };
      };

  profiles.pc.homeModule =
    { self', ... }:
    {
      home.packages = [ self'.packages.bloodshot ];
      agents.skills.packages = [ self'.packages.bloodshot ];
    };
}
