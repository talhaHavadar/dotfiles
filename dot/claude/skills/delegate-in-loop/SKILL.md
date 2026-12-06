---
name: delegate-in-loop
description: Split work by model tier. Sonnet implements, the current session reviews and sends feedback in a loop, Haiku does quick codebase scans.
disable-model-invocation: true
---

# Delegate in loop

The session model plans and reviews. Sonnet writes the code. Haiku does cheap
lookups. Pass `model` on every Agent call. Without it the subagent inherits the
session model and the split is lost.

## When to delegate

Delegate implementation when the change touches more than a couple of lines and
the goal is clear. Do a one-line fix, a config tweak or an answer to a question
yourself. A brief costs more than the edit.

## Sonnet: implementation

1. Scan first. Follow the `haiku-scans` rule, or use your own reads, to find the
   files, conventions and test setup the change needs.
2. Write the brief. Sonnet has none of your context, so include:
   - The goal and the observable behavior that makes it done.
   - The files and conventions it must follow, with paths.
   - The tests to add, through the public interface (see the testing rule), and
     the commands to run them.
   - What is out of scope.
   - What to report: files changed, commands run with their results, and
     anything it was unsure about.
3. Spawn the subagent with `model: "sonnet"`. For independent parts that touch
   different files, spawn one per part in one message. Parts that share files go
   to one agent.
4. Wait for the result. Do not also do the same work yourself.

## Review

Sonnet's report says what it intended. Read the actual diff.

1. Run `git diff` and read every changed file. Do not trust the summary.
2. Run the tests and linters yourself.
3. Check against the brief: behavior, scope creep, missing tests, weakened
   assertions, broken public contracts, security and error handling.
4. If it is good, say so and stop.
5. If not, send feedback with SendMessage to the same agent so it keeps its
   context. Each item names the file and line, says what is wrong, and says what
   you expect. Do not rewrite the code yourself unless the fix is trivial.
6. Review the new diff. Repeat at most three rounds. If a problem survives the
   third, fix it yourself or tell the user what is left.

## Report

Tell the user what changed, what you verified and how, how many review rounds it
took, and any open issues.

## Pitfalls

- Omitting `model` runs the subagent on the session model.
- A vague brief gets a guess. Put the paths and the done condition in it.
- Do not accept "all tests pass" without running them.
- Do not use Haiku for work whose result you cannot check cheaply.
