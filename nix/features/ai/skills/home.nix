{ config
, lib
, ...
}:
let
  skills_config = config.host.features.ai.skills;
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
    home.file =
      lib.genAttrs' skills (name:
        lib.nameValuePair ".claude/skills/${name}" {
          source = mkOutOfStoreSymlink "${skillsDir}/${name}";
        })
      // lib.genAttrs' agents (name:
        lib.nameValuePair ".claude/agents/${name}.md" {
          source = mkOutOfStoreSymlink "${agentsDir}/${name}.md";
        });
  };
}
