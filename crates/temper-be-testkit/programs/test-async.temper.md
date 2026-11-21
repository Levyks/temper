# Test async

A test ends only once the async work it started has run as far as it
can, so an `assert` in an `async` block counts, also one in a later
turn. These tests pass; `temper`'s own tests check that ones like them
that fail are reported (`async_tests_fail_when_they_should` in
`crates/tempest/tests/cli.rs`).

    test("an async block") {
      async { (): GeneratorResult<Empty> extends GeneratorFn =>
        assert(1 + 1 == 2) { "not shown" };
      }
    }

The first block waits for a promise that the second, which starts after
it, completes, so its `assert` runs in a later turn:

    test("a later turn") {
      let pb = new PromiseBuilder<Int>();
      async { (): GeneratorResult<Empty> extends GeneratorFn =>
        let n = await pb.promise orelse -1;
        assert(n == 1) { "later turn got ${n.toString()}" };
      }
      async { (): GeneratorResult<Empty> extends GeneratorFn =>
        pb.complete(1);
      }
    }
