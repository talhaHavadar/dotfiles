{ lib, ... }:
{
  options = {
    host.features.ai.skills = {
      enable = lib.mkOption {
        default = false;
        type = with lib.types; bool;
        description = "Claude Code skills managed in dot/claude/skills";
      };

      context7 = {
        enable = lib.mkOption {
          default = false;
          type = lib.types.bool;
          description = "Add the context7 MCP server to the user-scope ~/.claude.json";
        };
        secretsFile = lib.mkOption {
          default = null;
          type = with lib.types; nullOr str;
          description = ''
            Absolute path to a sops file holding the Context7 API key under
            the key context7_api_key. When null, the server is added without
            an API key.
          '';
        };
        ageIdentityFile = lib.mkOption {
          default = null;
          type = with lib.types; nullOr str;
          description = "age identity file sops uses to decrypt secretsFile, for example a YubiKey identity stub";
        };
      };
    };
  };
}
