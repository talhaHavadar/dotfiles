# Testing

A green build must mean nothing important broke. Tests describe what the system
does, not how it does it. Exercise the system through its public interface and
assert on what a user or caller would observe.

## Default

1. Cover a new feature with a functional, system or end-to-end test that goes
   through the public interface: HTTP API, CLI, UI, or a library's exported
   entrypoints. Assert on outcomes such as responses, output, exit codes and
   resulting state. Do not assert on internal calls.
2. A bug fix comes with a regression test at the tier where the bug showed up.
3. Treat every public contract as pinned by tests: paths, request and response
   shapes, flags, exit codes, file formats. A breaking change is deliberate and
   called out in the PR.
4. Prefer real dependencies, or stateful and recorded fakes, over mocks that
   verify a function was called.

## Small tests

Granular unit tests are discouraged, not banned. Write one below the public
interface only when that interface cannot reasonably cover the behavior:

- Parsers and codecs whose input space is too large to reach through the public
  interface. Use table or property tests.
- Safety invariants that must hold on every path.

Say in one line why the public interface could not cover it. Do not write tests
for constructors, getters, plumbing, or one test per function.

## When no test setup exists

If the project has no way to test through its public interface, stop and ask me
before writing tests. Do not fall back to unit tests silently.

## Trustworthy results

- A flaky test is a bug. Fix it or delete it. Do not add retries.
- Never weaken or remove an assertion to make a build pass without saying so.

## Project overrides

A project's own testing rule or CLAUDE.md names the real public interface,
tiers, tools and enforcement. Follow it where it is more specific. For the tier
selection playbook, use the `functional-testing` skill.
