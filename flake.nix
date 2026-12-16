{
  description = "sch-core - implementation and computation algorithms for the convex hulls";

  inputs.mc-rtc-nix.url = "github:mc-rtc/nixpkgs";
  inputs.sch-shared-tests = {
    url = "github:jrl-umi3218/sch-shared-tests";
    inputs.mc-rtc-nix.follows = "mc-rtc-nix";
  };

  outputs =
    inputs:
    inputs.mc-rtc-nix.lib.mkMcRtcModule inputs (
      { lib, ... }:
      let
        cppStandards = [
          "11"
          "17"
          "20"
        ];
        mkCppOverlay = std: _final: prev: {
          sch-core = prev.sch-core.overrideAttrs {
            cmakeFlags = prev.sch-core.cmakeFlags ++ [ "-DCMAKE_CXX_STANDARD=${std}" ];
          };
        };
      in
      {
        flakoboros = {
          overlays = [ inputs.sch-shared-tests.overlays.flakoboros ];

          overrideAttrs.sch-core =
            { drv-prev, pkgs-final, ... }:
            let
              fontconfigFile = pkgs-final.runCommand "sch-core-fontconfig" { } ''
                sed 's#/var/cache/fontconfig#/tmp/sch-core-fontconfig/system#' \
                  ${pkgs-final.fontconfig.out}/etc/fonts/fonts.conf > $out
              '';
            in
            {
              outputs = [
                "out"
                "doc"
              ];
              dontWrapQtApps = true; # XXX
              src = lib.cleanSource ./.;
              buildInputs = (drv-prev.buildInputs or [ ]) ++ [
                pkgs-final.sch-shared-tests
                pkgs-final.jrl-cmakemodulesv2
              ];
              cmakeFlags = (drv-prev.cmakeFlags or [ ]) ++ [
                "-DSCH_SHARED_TESTS_SOURCE_DIR=${pkgs-final.sch-shared-tests}"
                (lib.cmakeBool "BUILD_TESTING" true)
                (lib.cmakeBool "BUILD_DOCUMENTATION" true)
                (lib.cmakeBool "INSTALL_DOCUMENTATION" true)
              ];
              nativeBuildInputs = (drv-prev.nativeBuildInputs or [ ]) ++ [
                pkgs-final.doxygen
                pkgs-final.graphviz
              ];
              doCheck = true;
              env.FONTCONFIG_FILE = fontconfigFile;
              env.XDG_CACHE_HOME = "/tmp/sch-core-fontconfig";
              preBuild = ''
                mkdir -p "$XDG_CACHE_HOME/fontconfig" "$XDG_CACHE_HOME/system"
              '';
            };
          extends = lib.foldl' (acc: std: acc // { "cpp${std}" = mkCppOverlay std; }) { } cppStandards;
        };
      }
    );
}
