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

    let half(n: Int): Int throws Negative {
      if (n < 0) { throw new Negative(n) }
      n / 2
    }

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
      console.log("sure ${(sure(2) orelse []).length} ${(sure(-2) orelse []).length}");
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
sure 1 0
```
