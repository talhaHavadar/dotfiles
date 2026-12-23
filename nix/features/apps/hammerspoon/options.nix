{ lib, ... }:
{
  options = {
    host.features.apps.hammerspoon = {
      enable = lib.mkOption {
        default = false;
        type = with lib.types; bool;
        description = "Hammerspoon with the OBS stream area marker and window snapping";
      };
    };
  };
}
