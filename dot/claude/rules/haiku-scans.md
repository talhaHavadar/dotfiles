# Haiku scans

Use `model: "haiku"` for read-only lookups with a narrow question and a short
answer:

- Where is X defined or used.
- Which files match a naming or layout convention.
- What commands the project uses to build, test and lint.
- A summary of one small module.

Pass `model` on every Agent call. Without it the subagent inherits the session
model.

Send independent scans in one message so they run in parallel. Ask for paths
with line numbers and a short conclusion, not file dumps. Haiku finds locations.
It does not judge design or correctness, so read the code yourself before you
decide anything from a scan.

Do a lookup yourself when one or two direct reads or greps answer it. A
project's own rule or CLAUDE.md that says how to search or which agents to use
wins where it is more specific.
