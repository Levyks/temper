# `std/testing`: tests

`test` blocks run on `std/testing`, and you rarely import it yourself:

```temper
test("addition") {
  assert(1 + 1 == 2);                         // a default message on failure
  assert(2 * 2 == 4) { "multiplication too" } // or your own
}
// ✅
```

Assertions are *soft*: a failed `assert` records its message and the
test goes on, so one run reports every failure. Each backend runs tests
with its own framework (see [target languages](../backends/README.md)),
and `temper test` runs them on any backend or on the interpreter
([the command line](../tools/cli.md)).

A test ends only once the async work it started has run as far as it
can: no `async` block is ready to run and no I/O is in flight. So an
`assert` in an `async` block counts, even one after an `await`, and a
failure that escapes a block there fails the test that started it, not
the next one. A block still awaiting a promise that nothing settles is
left waiting, as at a program's end.

A test may `await` in its own body, which then runs as an `async` block:

```temper
let answer(): Promise<Int> {
  let pb = new PromiseBuilder<Int>();
  pb.complete(42);
  pb.promise
}

test("the answer comes") {
  assert(await answer() == 42);
}
// ✅
```

A broken promise that no `orelse` handles fails the test, as does one
that nothing settles, since the rest of the test never runs. An `await`
in a function inside the test, a block lambda's included, is that
function's own.

| Member | What it does |
|---|---|
| `Test` | A running test: what `assert` reports to |
| `Test.assert(ok, message)` | Records a failure, with `message()`, unless `ok` |
| `Test.assertHard(ok, message)` | The same, but stops the test |
| `Test.passing`, `messages()` | Whether it passes so far, and its failure messages |
| `runTest(f)`, `runTestCases(cases)`, `processTestCases(cases)`, `reportTestResults(…)` | How backends and the interpreter run a module's tests |

Source: [testing.temper.md](../../lib/std/testing/testing.temper.md).
