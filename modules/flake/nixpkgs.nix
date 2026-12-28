{ inputs, ... }:
let
  overlay =
    final: prev:
    let
      inherit (final) lib;

      hasLlamaFix =
        old: lib.any (flag: lib.hasInfix "GGML_VULKAN_SHADERC_SOURCE_DIR" flag) (old.cmakeFlags or [ ]);
      isVulkan = old: lib.hasInfix "with Vulkan support" (old.meta.description or "");
      hasHidParserFix = old: lib.hasInfix "flit_core" (old.postPatch or "");

      assertNoLlamaFix =
        old:
        assert lib.assertMsg (
          !(isVulkan old && hasLlamaFix old)
        ) "llama-cpp already has the Vulkan shaderc fix; drop the local patch";
        true;

      assertNoHidParserFix =
        old:
        assert lib.assertMsg (
          !(hasHidParserFix old)
        ) "hid-parser already has the flit-core 4 fix; drop the local patch";
        true;
    in
    {
      # todo: drop once https://github.com/NixOS/nixpkgs/pull/605331 lands
      llama-cpp = prev.llama-cpp.overrideAttrs (
        old:
        let
          shadercSources = final.runCommand "llama-cpp-shaderc-sources" { } ''
            cp -r --no-preserve=mode ${final.shaderc.src} $out
            ln -s ${final.glslang.src} $out/third_party/glslang
            ln -s ${final.spirv-tools.src} $out/third_party/spirv-tools
            ln -s ${final.spirv-headers.src} $out/third_party/spirv-headers
          '';
        in
        lib.optionalAttrs (isVulkan old) {
          nativeBuildInputs =
            assert assertNoLlamaFix old;
            lib.filter (input: (input.pname or "") != "shaderc") (old.nativeBuildInputs or [ ])
            ++ [ final.python3 ];
          cmakeFlags =
            assert assertNoLlamaFix old;
            (old.cmakeFlags or [ ])
            ++ [ (lib.cmakeFeature "GGML_VULKAN_SHADERC_SOURCE_DIR" shadercSources.outPath) ];
        }
      );

      # todo: drop once https://github.com/NixOS/nixpkgs/pull/607160 lands
      python3Packages = prev.python3Packages.overrideScope (
        _self: super: {
          hid-parser = super.hid-parser.overridePythonAttrs (
            old:
            assert assertNoHidParserFix old;
            {
              postPatch = (old.postPatch or "") + ''
                substituteInPlace pyproject.toml \
                  --replace-fail "'flit_core >=3.2,<4'" "'flit_core'"
              '';
            }
          );
        }
      );
    };
in
{
  perSystem =
    { system, ... }:
    {
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [ overlay ];
      };
    };
}
