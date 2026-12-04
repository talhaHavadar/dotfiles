{ lib, ... }:
{
  options = {
    host.features.bash-integration = {
      enable = lib.mkOption {
        default = true;
        type = with lib.types; bool;
        description = "Handy bash commands and settings";
      };
      blesh.enable = lib.mkOption {
        default = true;
        type = with lib.types; bool;
        description = "Use ble.sh as the bash line editor";
      };
    };
  };
}
