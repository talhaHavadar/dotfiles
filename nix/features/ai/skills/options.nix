{ lib, ... }:
{
  options = {
    host.features.ai.skills = {
      enable = lib.mkOption {
        default = false;
        type = with lib.types; bool;
        description = "Claude Code skills managed in dot/claude/skills";
      };
    };
  };
}
