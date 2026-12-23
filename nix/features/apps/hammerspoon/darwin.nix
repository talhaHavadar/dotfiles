{
  config,
  lib,
  ...
}:
let
  hammerspoon_config = config.host.features.apps.hammerspoon;
in
with lib;
{
  config = mkIf (hammerspoon_config.enable) {
    homebrew = {
      enable = true;
      casks = [
        "hammerspoon"
      ];
    };
  };
}
