# Async functions

An `async` function gives a promise at once, and its body, which may
`await`, runs in a later turn. Its value, or what it returns, completes
the promise, and an error that leaves it breaks the promise, so it needs
its `try`, as it would in another function.

    export interface Port {
      public ask(n: Int): Promise<Int>;
    }

    export sealed interface AskError extends Error {}
    export class Negative(public n: Int) extends AskError {}

A method may be `async`, whatever it implements, and use `this`:

    export class Doubler() extends Port {
      public var calls: Int = 0;
      public async ask(n: Int): Promise<Int> {
        calls += 1;
        if (n < 0) { throw new Negative(n); }
        n * 2
      }
    }

An `await` straight into a property:

    export class Gauge(public var level: Int) {
      public async fill(port: Port, n: Int): Promise<Int> {
        level = try await port.ask(n);
        level
      }
    }

    export async let askTwice(port: Port, n: Int): Promise<Int> {
      let first = try await port.ask(n);
      try await port.ask(first)
    }

Every branch returns, some before any `await`:

    async let describe(port: Port, n: Int): Promise<String> {
      if (n == 0) { return "zero"; }
      let r = await port.ask(n) orelse -1;
      if (r < 0) {
        return "failed";
      } else {
        return "got ${r}";
      }
    }

One branch returns, and another gives the value:

    sealed interface Source {}
    class Fixed(public n: Int) extends Source {}
    class Asked(public n: Int) extends Source {}

    async let read(source: Source, port: Port): Promise<Int> {
      when (source) {
        is Asked -> do { return try await port.ask(source.n); }
        is Fixed -> source.n;
      }
    }

    let half(n: Int): Int throws Negative {
      if (n < 0) { throw new Negative(n) }
      n / 2
    }

An `await` before a value whose branches may return, or fail:

    async let sorted(source: Source, port: Port): Promise<String> {
      let first = try await port.ask(1);
      when (source) {
        is Fixed -> do {
          let n = source.n;
          if (n > first) { return "high"; }
          "low ${n}"
        }
        is Asked -> "half ${try half(source.n)}";
      }
    }

Before an `await`, a call that may fail with any error of a root, and then a
`throw` of one of them:

    let any(n: Int): Int throws AskError {
      if (n > 90) { throw new Negative(n); }
      n
    }

    export class Checker(private port: Port) {
      public var limit: Int? = 50;
      public within(n: Int): Boolean { n >= 0 && (limit ?? 0) != n }
      public async check(n: Int): Promise<Int> {
        let m = try any(n);
        if (!within(m)) { throw new Negative(0); }
        let got = await port.ask(m) catch (e) { throw new Negative(-1); };
        got
      }
    }

A handler that does something before it throws, after an `await` and where
the value may be null, and a function that ends in a loop that never does:

    async let noted(port: Port, n: Int): Promise<Int?> {
      let got: Int? = await port.ask(n) catch (e) {
        console.log("noted");
        throw new Negative(-2);
      };
      got
    }

    let firstOver(limit: Int): Int {
      var i = 1;
      while (true) {
        if (i > limit) { return i; }
        i *= 2;
      }
      panic()
    }

An `await` in a loop, and a generic function:

    async let total(port: Port): Promise<Int> {
      var sum = 0;
      for (var i = 0; i < 4; i += 1) {
        if (i == 2) { continue; }
        let one = try await port.ask(i);
        sum += one;
      }
      sum
    }

    async let later<T extends AnyValue>(x: T): Promise<T> { x }

What broke a promise is the cause of the `BrokenPromise` that `await`
throws, the same one through any number of `async` functions, and none
where `breakPromise` gave no reason:

    async let deep(port: Port): Promise<Int> { try await askTwice(port, -7) }

    async let halved(n: Int): Promise<Int> { try half(n) }

    let broken(): Promise<Int> {
      let done = new PromiseBuilder<Int>();
      done.breakPromise();
      done.promise
    }

    async let through(): Promise<Int> { try await broken() }

    let why(e: BrokenPromise): String {
      let cause = e.cause;
      when (cause) {
        is Negative -> "negative ${cause.n}";
        else -> cause?.message ?? "none";
      }
    }

    async let explain(p: Promise<Int>): Promise<String> {
      do { "gave ${await p}" } catch (e) { why(e) }
    }

A body may fail with errors of several libraries, each in a turn of its
own, and end in a `throw`, whatever its result's type:

    async let search(port: Port, n: Int): Promise<List<Int>> {
      for (var i = 1; i < 3; i += 1) {
        let got = try await port.ask(i);
        if (got == n) { return [i]; }
      }
      throw new Negative(-n)
    }

    let sure(n: Int): List<Int> throws Negative {
      let ls: List<Int> = do {
        if (n > 0) { return [n]; }
        throw new Negative(n)
      };
      ls
    }

    async let found(port: Port, n: Int): Promise<Int> {
      do { (await search(port, n)).length } catch (e) {
        let cause = e.cause;
        when (cause) { is Negative -> cause.n; else -> 0; }
      }
    }

A handler, of an `await` or not, may return too:

    async let tried(port: Port, n: Int): Promise<String> {
      let got = await port.ask(n) catch (e) { return "no: ${why(e)}"; };
      let part = half(got - 8) catch (e) { return "low ${e.n}"; };
      let more = half(part) catch (e) {
        console.log("less ${e.n}");
        throw e;
      };
      if (more > 9) { return "more"; }
      "gave ${part}"
    }

One block awaits them all, so what's logged is in order on every
backend:

    let doubler = new Doubler();
    async { (): GeneratorResult<Empty> extends GeneratorFn =>
      console.log("twice ${await askTwice(doubler, 3) orelse -1}");
      console.log("fails ${await askTwice(doubler, -3) orelse -1}");
      console.log(await describe(doubler, 0) orelse "?");
      console.log(await describe(doubler, 1) orelse "?");
      console.log(await describe(doubler, -1) orelse "?");
      console.log("asked ${await read(new Asked(5), doubler) orelse -1}");
      console.log("fixed ${await read(new Fixed(5), doubler) orelse -1}");
      console.log("total ${await total(doubler) orelse -1}");
      console.log(await later("later") orelse "?");
      console.log("calls ${doubler.calls}");
      console.log(await explain(doubler.ask(4)) orelse "?");
      console.log(await explain(deep(doubler)) orelse "?");
      console.log(await explain(halved(-5)) orelse "?");
      console.log(await explain(broken()) orelse "?");
      console.log(await explain(through()) orelse "?");
      console.log("found ${await found(doubler, 4) orelse 0}");
      console.log("found ${await found(doubler, 5) orelse 0}");
      console.log(await sorted(new Fixed(9), doubler) orelse "?");
      console.log(await sorted(new Fixed(1), doubler) orelse "?");
      console.log(await sorted(new Asked(3), doubler) orelse "?");
      console.log(await sorted(new Asked(-3), doubler) orelse "?");
      let checker = new Checker(doubler);
      console.log(await explain(checker.check(4)) orelse "?");
      console.log(await explain(checker.check(50)) orelse "?");
      console.log(await explain(checker.check(99)) orelse "?");
      console.log(await tried(doubler, 5) orelse "?");
      console.log(await tried(doubler, 1) orelse "?");
      console.log(await tried(doubler, -1) orelse "?");
      let kept = await noted(doubler, 3) orelse null;
      let lost = await noted(doubler, -3) orelse null;
      console.log("${kept ?? 0} ${lost ?? 0}");
      console.log("over ${firstOver(20)}");
      console.log("sure ${(sure(2) orelse []).length} ${(sure(-2) orelse []).length}");
      let gauge = new Gauge(0);
      let filled = await gauge.fill(doubler, 6) orelse 0;
      console.log("gauge ${gauge.level} ${filled}");
    }

```log
twice 12
fails -1
zero
got 2
failed
asked 10
fixed 5
total 8
later
calls 9
gave 8
negative -7
negative -5
broken promise
broken promise
found 1
found -5
high
low 1
half 1
?
gave 8
negative 0
negative 99
gave 1
low -6
no: negative -1
noted
6 0
over 32
sure 1 0
gauge 12 12
```
