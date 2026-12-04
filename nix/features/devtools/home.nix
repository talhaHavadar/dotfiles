{ inputs
, config
, lib
, pkgs
, ...
}:
let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  devtools_config = config.host.features.devtools;
in
{

  config = lib.mkIf devtools_config.enable {
    home.packages =
      with pkgs;
      [
        inputs.sparse.packages.${pkgs.stdenv.hostPlatform.system}.default
        git
        jujutsu
        uv
        nodejs_24
        qemu
        dtc
        gh
        openocd
        stripe-cli
        wget
        gperf
        viu
        herdr
        just
        lima
      ]
      ++ lib.optionals (!isDarwin) [
        rpi-imager
        kicad
      ]
      ++ lib.optionals (devtools_config.ai.enable) [
        codex
        claude-code
        github-copilot-cli
      ]
      ++ lib.optionals (devtools_config.build-tools.cpp.enable) [
        clang
        cmake
        ninja
        # nixpkgs ccache lists elfutils (Linux-only) as a check input, so skip checks on darwin
        (if isDarwin then ccache.overrideAttrs { doCheck = false; } else ccache)
      ];
  };
}
