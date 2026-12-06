{ config
, lib
, pkgs
, ...
}:
let
  skills_config = config.host.features.ai.skills;
  devtools_config = config.host.features.devtools;
  neovim_config = config.host.features.apps.neovim;
  packaging_enabled = config.host.features.debian-packaging.enable;
  settingsFile = "${config.home.homeDirectory}/.claude/settings.json";
  jq = "${pkgs.jq}/bin/jq";
  pluginFilter =
    if packaging_enabled then ''
      .extraKnownMarketplaces["debian-packager-ai"] = {
        source: { source: "github", repo: "talhaHavadar/debian-packager-ai-plugin" }
      }
      | .enabledPlugins["debian-packager@debian-packager-ai"] = true
    '' else ''
      del(.extraKnownMarketplaces["debian-packager-ai"])
      | del(.enabledPlugins["debian-packager@debian-packager-ai"])
    '';
  hooksDir = "${config.home.homeDirectory}/.config/dotfiles/dot/claude/hooks";
  hooksFilter = ''
    def mine: (.hooks // []) | any((.command // "") | contains("/dot/claude/hooks/"));
    .hooks.PostToolUse = (
      ((.hooks.PostToolUse // []) | map(select(mine | not)))
      + [{ matcher: "Write|Edit|MultiEdit", hooks: [{ type: "command", command: "${hooksDir}/wrap-text.sh" }] }]
    )
    | .hooks.PreToolUse = (
      ((.hooks.PreToolUse // []) | map(select(mine | not)))
      + [{ matcher: "Bash", hooks: [{ type: "command", command: "${hooksDir}/check-commit-width.sh" }] }]
    )
  '';
  settingsFilter = "${hooksFilter} | (${pluginFilter})";
  mkOutOfStoreSymlink = config.lib.file.mkOutOfStoreSymlink;
  skillsDir = "${config.home.homeDirectory}/.config/dotfiles/dot/claude/skills";
  skills = [
    "unslop"
    "no-comments"
    "functional-testing"
  ];
  rulesDir = "${config.home.homeDirectory}/.config/dotfiles/dot/claude/rules";
  rules = [
    "context7"
    "testing"
  ];
  agentsDir = "${config.home.homeDirectory}/.config/dotfiles/dot/claude/agents";
  agents = [
    "comment-reviewer"
  ];
in
{
  config = lib.mkIf skills_config.enable {
    assertions = [
      {
        assertion = devtools_config.enable && devtools_config.ai.enable;
        message = "host.features.ai.skills.enable requires host.features.devtools.enable and host.features.devtools.ai.enable";
      }
      {
        assertion = neovim_config.enable;
        message = "host.features.ai.skills.enable requires host.features.apps.neovim.enable (the wrap-text hook runs nvim headless)";
      }
    ];

    home.file =
      lib.genAttrs' skills
        (name:
          lib.nameValuePair ".claude/skills/${name}" {
            source = mkOutOfStoreSymlink "${skillsDir}/${name}";
          })
      // lib.genAttrs' rules (name:
        lib.nameValuePair ".claude/rules/${name}.md" {
          source = mkOutOfStoreSymlink "${rulesDir}/${name}.md";
        })
      // lib.genAttrs' agents (name:
        lib.nameValuePair ".claude/agents/${name}.md" {
          source = mkOutOfStoreSymlink "${agentsDir}/${name}.md";
        });

    home.activation.claudeDebianPackagerPlugin = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      settings=${lib.escapeShellArg settingsFile}
      run mkdir -p "$(dirname "$settings")"
      [ -s "$settings" ] || echo '{}' > "$settings"
      if [ -s "$settings" ]; then
        merged="$(${jq} ${lib.escapeShellArg settingsFilter} "$settings")" || {
          echo "claude settings.json is not valid JSON, skipping plugin setup" >&2
          merged=""
        }
        if [ -n "$merged" ] && [ "$merged" != "$(${jq} . "$settings")" ]; then
          tmp="$(mktemp "$settings.XXXXXX")"
          printf '%s\n' "$merged" > "$tmp"
          run mv "$tmp" "$settings"
        fi
      fi
    '';
  };
}
