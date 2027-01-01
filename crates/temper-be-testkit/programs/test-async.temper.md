# Test async

A test ends only once the async work it started has run as far as it
can, so what fails there fails that test: a soft `assert` in an `async`
block, one in a later turn, after an `await`, a `test.fail`, and a
panic. Each counts for the test that started the block, not the next
one, and a test whose block passes passes.

    test("fails in an async block") {
      async { (): GeneratorResult<Empty> extends GeneratorFn =>
        assert(1 + 1 == 3) { "failed in async" };
      }
    }

    test("passes in an async block") {
      async { (): GeneratorResult<Empty> extends GeneratorFn =>
        assert(1 + 1 == 2) { "not shown" };
      }
    }

The first block waits for a promise that the second, which starts after
it, completes, so its `assert` runs in a later turn:

    test("fails in a later turn") {
      let pb = new PromiseBuilder<Int>();
      async { (): GeneratorResult<Empty> extends GeneratorFn =>
        let n = await pb.promise orelse -1;
        assert(n == 2) { "later turn got ${n.toString()}" };
      }
      async { (): GeneratorResult<Empty> extends GeneratorFn =>
        pb.complete(1);
      }
    }

    test("passes after a later turn") {
      assert(1 + 1 == 2);
    }

    test("fails hard in an async block") { test =>
      async { (): GeneratorResult<Empty> extends GeneratorFn =>
        test.fail("failed hard in async");
      }
    }

    test("dies in an async block") {
      async { (): GeneratorResult<Empty> extends GeneratorFn =>
        panic();
      }
    }

    test("passes after") {
      assert(1 + 1 == 2);
    }

A block that waits for a promise nothing completes stays waiting, and
its test ends once nothing else can run, passing, as nothing failed:

    test("waits on nothing") {
      let never = new PromiseBuilder<Int>();
      async { (): GeneratorResult<Empty> extends GeneratorFn =>
        let n = await never.promise orelse -1;
        assert(false) { "ran ${n}" };
      }
    }

A test's own failure wins over what fails after it, as its async work
and its soft failures, which still end it, so it fails saying why it
did, here by reading past a list's end:

    test("own failure wins") { test =>
      assert(false) { "soft failure" };
      async { (): GeneratorResult<Empty> extends GeneratorFn =>
        test.fail("async failure");
      }
      let ls = [1];
      assert(ls[5] == 1);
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
      let n = try await soon(1);
      assert(n == 1);
      if (try await soon(n) == 1) {
        assert(try await soon(2) == 2);
      } else {
        assert(false);
      }
      let r = await broken() orelse 5;
      assert(r == 5);
    }

    test("returns after an await") { t =>
      if (try await soon(1) == 1) { return; }
      t.assert(false) { "unreached" };
    }

    test("returns in a handler") {
      let n = await soon(1) catch (e) { return; };
      let m = await broken() catch (e) { return; };
      assert(false) { "went on ${n} ${m}" };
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

What stops the body fails the test: an assertion, soft or hard, any
error, which needs its `try` there as in a test that doesn't await, and a
promise that nothing settles, after which the rest would never run:

    sealed interface PortError extends Error {}
    class PortClosed(public port: Int) extends PortError {}
    let open(port: Int): Int throws PortClosed { throw new PortClosed(port) }

    test("fails after an await") {
      let n = try await soon(1);
      assert(n == 2) { "own await got ${n.toString()}" };
    }

    test("fails hard after an await") { test =>
      let n = try await soon(1);
      test.assertHard(n == 2) { "own hard got ${n.toString()}" };
      test.assert(false) { "went on" };
    }

    test("awaits a broken promise") {
      try await broken();
      assert(false) { "went on" };
    }

    test("throws after an await") {
      let n = try await soon(1);
      try open(n);
      assert(false) { "went on" };
    }

    test("never ends") {
      try await new PromiseBuilder<Int>().promise;
      assert(false) { "went on" };
    }

Each failing test, with what its failure says:

```failures
fails in an async block: failed in async
fails in a later turn: later turn got 1
fails hard in an async block: failed hard in async
fails after an await: own await got 1
fails hard after an await: own hard got 1
awaits a broken promise: broken promise
throws after an await: port closed (port: 1)
never ends: the test still awaits a promise that nothing settles
```

```failures ~cpp ~lua
own failure wins: index 5 out of bounds for length 1
```

C++ and Lua run an `async` block's first step at once, in the body, so
there its `test.fail` ends the test first:

```failures cpp lua
own failure wins: async failure
```

What `panic()` says, as each backend's runner reports it:

```failures interp
dies in an async block: Panicked: panic()
```

```failures cpp
dies in an async block: Panicked: panic
```

```failures rust
dies in an async block: explicit panic
```

```failures csharp dart java js lua py
dies in an async block: panic
```

What no failure says:

```absent
waits on nothing: ran
fails hard after an await: went on
awaits a broken promise: went on
throws after an await: went on
```
