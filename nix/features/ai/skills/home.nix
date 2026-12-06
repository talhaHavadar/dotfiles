{ config
, lib
, pkgs
, ...
}:
let
  skills_config = config.host.features.ai.skills;
  devtools_config = config.host.features.devtools;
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
  mkOutOfStoreSymlink = config.lib.file.mkOutOfStoreSymlink;
  skillsDir = "${config.home.homeDirectory}/.config/dotfiles/dot/claude/skills";
  skills = [
    "unslop"
    "no-comments"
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
    ];

    home.file =
      lib.genAttrs' skills
        (name:
          lib.nameValuePair ".claude/skills/${name}" {
            source = mkOutOfStoreSymlink "${skillsDir}/${name}";
          })
      // lib.genAttrs' agents (name:
        lib.nameValuePair ".claude/agents/${name}.md" {
          source = mkOutOfStoreSymlink "${agentsDir}/${name}.md";
        });

    home.activation.claudeDebianPackagerPlugin = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      settings=${lib.escapeShellArg settingsFile}
      ${lib.optionalString packaging_enabled ''
        run mkdir -p "$(dirname "$settings")"
        [ -s "$settings" ] || echo '{}' > "$settings"
      ''}
      if [ -s "$settings" ]; then
        merged="$(${jq} ${lib.escapeShellArg pluginFilter} "$settings")" || {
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
