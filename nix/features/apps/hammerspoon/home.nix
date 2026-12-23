{
  config,
  lib,
  pkgs,
  ...
}:
let
  hammerspoon_config = config.host.features.apps.hammerspoon;
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  mkOutOfStoreSymlink = config.lib.file.mkOutOfStoreSymlink;
in
{
  config = lib.mkIf (hammerspoon_config.enable && isDarwin) {
    home.file = {
      ".hammerspoon".source = mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/dotfiles/dot/hammerspoon";
    };
  };
}
