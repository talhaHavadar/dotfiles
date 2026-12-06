---
name: functional-testing
description: Playbook for choosing the test tier and writing functional, system or end-to-end tests that assert on observable behavior instead of granular unit tests. Use when adding or changing a feature, fixing a bug that needs a regression test, planning tests for a diff, reviewing test quality, or deciding whether a unit test is justified.
---

# Functional testing

Applies the global testing rule. Read `~/.claude/rules/testing.md` first. A
project rule overrides this skill where it is more specific.

## Step 1: Find the public interface

Read the project's testing rule, CLAUDE.md and existing tests. Name the
interface a user or caller touches: HTTP API, CLI, UI, library entrypoints,
booted image. Existing tests show the test setup already in use. Reuse it.

If no test setup exists, stop and ask me. Propose the smallest test setup that
drives the real system through its public interface.

## Step 2: Pick the tier

Choose the highest tier that can observe the behavior.

| Change touches                                                    | Tier                                                      |
| ----------------------------------------------------------------- | --------------------------------------------------------- |
| Request handling, business flows, output, state                   | Functional: real app through its public interface         |
| Boot, services, packaging, image contents, networking, deployment | System: built artifact run in a VM or container           |
| Real hardware or third-party services                             | Write the scenario so it also runs against the real thing |
| Parser, codec or safety invariant with a huge input space         | Small table or property test, with a one-line reason      |

## Step 3: Write the scenario

1. Arrange state through the public interface or a realistic fake.
2. Act the way a user would.
3. Assert on observable outcomes: response body and status, stdout and exit
   code, stored state, emitted events.
4. Name the test after the behavior, for example
   `rejects_login_after_five_failures`, not after a function.

## Step 4: Check the test

- Break the behavior in the code. The test must fail. If it still passes, it
  asserts too little.
- Rename or restructure an internal function. The test must still pass. If it
  fails, it is coupled to the implementation.
- Run it several times. A flaky result is a bug, not a retry.

## Fakes and mocks

- Prefer the real dependency, run locally or in a container.
- When faking, fake at the system boundary and keep state, so the real code
  above it runs.
- A mock that only verifies a call happened is an assertion on internals. Avoid
  it.

## Review checklist

- Does the change have a test through the public interface?
- Does a bug fix have a regression test at the tier where it appeared?
- Are public contract changes pinned and called out?
- Does each below-interface test carry its reason?
- Were any assertions weakened or removed, and is that stated?
