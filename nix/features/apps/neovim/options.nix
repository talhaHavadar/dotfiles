{ lib, ... }:
{
  options = {
    host.features.apps.neovim = {
      enable = lib.mkOption {
        default = false;
        type = lib.types.bool;
        description = "Text editor";
      };
      swift = {
        enable = lib.mkOption {
          default = false;
          type = lib.types.bool;
          description = "Enable Swift Language Support";
        };
      };
    };
  };
}
