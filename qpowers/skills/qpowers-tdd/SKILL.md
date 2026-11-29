---
name: qpowers-tdd
description: Use when implementing any feature, port or bug fix, before writing production code. Red, green, refactor, with the evidence written down.
---

# qpowers: test-driven development

Write the test first. Watch it fail. Write the least code that makes it pass.
If you never saw the test fail, you do not know that it tests anything.

**No production code without a failing test first.** Code written before its test
gets deleted, not kept as a reference and not adapted. Exceptions (throwaway spikes,
generated code, config files) only when the user or the brief says so.

## The cycle
1. **RED: one test, one behavior.** A clear name that says the behavior. Real code,
   no mocks unless a dependency is slow or external.
2. **Watch it fail.** Run the focused test. It must fail, not error, and fail for the
   reason you expect (the feature is missing, not a typo or a bad import). If it
   passes, it tests existing behavior: fix the test. If it errors, fix the error and
   run again.
3. **GREEN: the least code that passes.** No extra options, no other refactors, nothing
   the test does not demand.
4. **Watch it pass.** Run the focused test: it passes, and the output is clean (no
   warnings, no stray logs).
5. **REFACTOR** only while green: remove duplication, improve names. Run again.
6. Next behavior: back to 1.

Before you call the work done, run the project's **full** test gate, not only your
file. Any failure in that run, including one you did not cause, goes in your report
by name.

## Tests that catch something
- **Name the break first:** before writing a test, say which production change would
  make it fail. If only a deliberate decision could fail it (a constant's value, exact
  wording), test the behavior that depends on the decision instead.
- **Literal expectations:** expected values are literals, hand-checked fixtures or
  reference vectors. Never compute the expected value with the code under test or its
  helpers; that assertion passes no matter what the code does.
- **Real behavior, not mocks:** assert on outputs, side effects and errors of the real
  code. A test that only checks a mock was called tests the mock.
- **Your contract, not the framework:** test what your code promises at its
  boundaries, not the libraries under it.
- **No test-only code in production files.** Helpers live with the tests.
- **Errors are behavior:** for code that rejects input, each rejection case is its own
  test, asserting the specific error.

## Evidence (goes in your report)
- RED: the command, the relevant failing output, and why that failure was expected.
- GREEN: the command and the passing output.
- The full gate: the command and its summary line.

## Red flags: stop and restart from RED
- Code before its test, or a test written after the code.
- A new test that passes straight away.
- You cannot explain why the test failed.
- "Too simple to test", "I'll test after", "I already checked it by hand".
