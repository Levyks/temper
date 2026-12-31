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

A test whose own body awaits runs as an `async` block does, and ends
when that body does, also through a `return`:

    let soon(n: Int): Promise<Int> {
      let pb = new PromiseBuilder<Int>();
      async { (): GeneratorResult<Empty> extends GeneratorFn =>
        pb.complete(n);
      }
      pb.promise
    }

    let broken(): Promise<Int> {
      let pb = new PromiseBuilder<Int>();
      pb.breakPromise();
      pb.promise
    }

    test("awaits") {
      let n = await soon(1);
      assert(n == 1);
      if (await soon(n) == 1) {
        assert(await soon(2) == 2);
      } else {
        assert(false);
      }
      let r = await broken() orelse 5;
      assert(r == 5);
    }

    test("returns after an await") { t =>
      if (await soon(1) == 1) { return; }
      t.assert(false) { "unreached" };
    }

    test("awaits in a loop") {
      var sum = 0;
      for (var i = 0; i < 4; i += 1) {
        if (i == 1) { continue; }
        if (i == 3) { break; }
        let k = await soon(i) orelse -1;
        assert(k == i);
        sum += k;
      }
      assert(sum == 2);
    }
