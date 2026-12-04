---
name: no-comments
description: Review the comment lines this branch adds with the comment-reviewer subagent and apply its findings. Works in any repository. Use before a commit or PR when the branch adds comments, or when a no-comments gate blocks a git commit.
---

# No comments

The `comment-reviewer` subagent judges the comments this branch adds. It did not write them, so it judges the code and not the author's reasons.

## Project config

If `.claude/no-comments.md` exists in the repository, read it. It may hold these sections, all optional:

- `Scope`: pathspecs to review, one per line. Default: the whole repository.
- `Rules`: extra keep or delete rules for this project. Pass them to the reviewer.
- `Checks`: commands to run after the edits, such as a linter or the compiler.
- `Record`: a command to run as the last step, such as a commit gate's `--record`.

## Steps

1. Run `scripts/list-comments.sh <Scope pathspecs>` from this skill's directory. If it prints nothing, stop. There is nothing to review.
2. Spawn the `comment-reviewer` subagent. Pass it the list, and the `Rules` section if there is one. Leave out why the comments were written.
3. Check the report. Each line must name a listed comment and start with KEEP, DELETE, RESHAPE or ENCODE. Each KEEP must name a keep-list item. Change a KEEP for an external constraint to DELETE if the code next to it does not use the external thing it names. If the report breaks these rules, spawn the reviewer once more and name the problem. If the second report breaks them too, stop and tell the user.
4. Delete each comment the report marks DELETE.
5. Do each RESHAPE that fits in this change. If one needs a design change, add it to the open work in your report. The comment stays deleted either way.
6. For each ENCODE, ask the user whether to add the lint, type or test. In a run with nobody to ask, add it to the open work instead.
7. Run each command in `Checks`.
8. Run the list again. If your fixes added comment lines, repeat steps 2 to 7 for them once. Then run the `Record` command if there is one.
9. Report the number of comments deleted and kept, the reshapes and encodings you made, and the open work.
