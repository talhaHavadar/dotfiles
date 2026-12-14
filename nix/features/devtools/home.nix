{ inputs
, config
, lib
, pkgs
, ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  isLinux = builtins.match ".*-linux" system != null;
  isNixOS = isLinux && builtins.pathExists /etc/NIXOS;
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
      ]
      ++ lib.optionals (isLinux) [
        (kicad.override { pythonOnPath = !isNixOS; })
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
