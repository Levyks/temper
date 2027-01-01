# Modules

A library of ten modules: this one, `helpers`, and `helpers/deep`,
which `helpers` imports too, and which run in that order, each after
those it imports; `core`, whose C# namespace would hide the runtime's
class `Core`; `client`, which imports this one, as a library's tests
may, so this one can't run it first; and `machine`, which uses
`state`'s classes, a function of `parts/regex`, and std's regex
module. C# namespaces would hide those classes there (`State` is a
namespace too, and `Parts` one above `parts/regex`'s), and both regex
modules' classes of functions are `RegexGlobal`. This module's own
`Engine` shares its name with `state`'s, which C++ keeps apart. The
ninth, `garage`, imports all of `state` with `let { ... }`, but
declares its own sealed `Engine` in a file read after it and imports
`core`'s `Ratio` as `Parts`: its explicit names beat the wildcard's.

Imports name functions, a `let`, and a `var`, which an import copies
when it runs, as the interpreter and Kotlin's backends read it, so
later writes don't show here; an alias, which lets a module declare
its own name as another module exports; and an instance extension,
which `n.doubled()` calls.

    let { twice as double, bump, calls, intDoubled } = import("./helpers");
    let { greet } = import("./helpers/deep");
    let { share } = import("./core");
    let { describe } = import("./machine");

    class Engine(public name: String) {}

This module's `base` is its own, and not exported; the helpers' is
imported as `helperBase`.

    let { base as helperBase } = import("./helpers");
    let base = 1;

    export let sum(n: Int): Int {
      double(n) + helperBase + base
    }

    console.log(greet("modules"));
    console.log("sum ${sum(3).toString()}");
    console.log("share ${share(7, 2).toString()} ${21.doubled()}");
    console.log("${new Engine("own").name}, ${describe()}");
    bump();
    bump();
    console.log("calls ${calls.toString()}");

```log
hello, helpers from deep
hello, modules from deep
sum 17
share 3 42
own, state 1 engine 4 parts 5
calls 0
```

    console.log("calls now ${bump().toString()}");

```log
calls now 3
```

`helpers`' `@fun` interface `Rule` types a local here and its
`applied`'s parameter there.

    let { Rule, applied } = import("./helpers");

    export let ruled(n: Int): Int {
      let rule: Rule = fn (x: Int): Int { x + 3 };
      applied(rule, n)
    }

    console.log("ruled ${ruled(4).toString()}");

```log
ruled 7
```

`core`'s `Ratio` has an `@operator("==")` method, which `==` calls
here too, with a nullable side or not.

    let { Ratio, ratioOf } = import("./core");
    let half = new Ratio(1, 2);
    console.log("${half == new Ratio(2, 4)} ${ratioOf(3, 6) == half} ${half != ratioOf(1, 0)}");

```log
true true true
```

Overrides where errors are results (Rust, C++), whose methods take a
role that can't fail as a plain function, but a type parameter's value
as the role. `Applies`'s method is plain; `On`'s, generic, isn't,
nor are those of `Again` and `Plainly`, which extend it, redeclaring its
method or not; `imports-library`'s classes join them, which are fixed
here before. `Paired` joins `Steps` and `On` here, which can't
change `Steps`, as `imports-library`'s `OnlySteps` extends it alone.
Of strings, as Java's `IntUnaryOperator` for a `Mapper<Int, Int>`
can't override a generic method's `Function` yet.

    export interface Applies { apply(f: Mapper<String, String>): String; }
    export interface On<T> { apply(f: T): String; }
    export interface Again extends On<Mapper<String, String>> {
      apply(f: Mapper<String, String>): String;
    }
    export interface Plainly extends On<Mapper<String, String>> {}
    export interface Steps { apply(f: Mapper<String, String>): String; }
    export class Paired(public s: String) extends Steps, On<Mapper<String, String>> {
      public apply(f: Mapper<String, String>): String { f(s) }
    }
    export let viaApplies(a: Applies): String { a.apply { (x: String): String => "${x}1" } }
    export let viaSteps(a: Steps): String { a.apply { (x: String): String => "${x}2" } }
    export let viaOn<T>(a: On<T>, f: T): String { a.apply(f) }
    export let viaAgain(a: Again): String { a.apply { (x: String): String => "${x}3" } }
    export let viaPlainly(a: Plainly): String { a.apply { (x: String): String => "${x}4" } }

    let tripled: Mapper<String, String> = fn (x: String): String { "${x}t" };
    let paired = new Paired("a");
    let added = paired.apply { (x: String): String => "${x}5" };
    console.log("paired ${viaSteps(paired)} ${viaOn(paired, tripled)} ${paired.apply(tripled)} ${added}");

```log
paired a2 at at a5
```

A spread of `state`'s `@data` classes, which Rust builds by their
constructors, as their structs are private to `state`, and C++ copies.
Host code copies them too (be-java's and be-js's `tests/host`).

    let { Spot, Tag, Both } = import("./state");
    let moved = { ...new Spot(1, 2), y: 5 };
    let tag = { ...new Tag("t"), size: 3 };
    let both: Both<String?> = { ...new Both<String?>(null, "b"), second: "c" };
    let names = "${tag.name ?? "-"} ${both.first ?? "-"} ${both.second ?? "-"}";
    console.log("spot ${moved.x} ${moved.y} ${names} ${tag.with(1)}");

```log
spot 1 5 t - c 4
```

`garage`'s `Engine` and `Parts` are its own and `core`'s, though it
imports all of `state`'s exports too.

    let { garage } = import("./garage");
    console.log(garage());

```log
diesel 2 parts 2 state 3
```

`garage/marks` has only constants. `parts/regex`'s `Wheel` calls functions
of both modules named `regex`, its own and std's, whose Java classes of
functions are both `RegexGlobal`.

    let { Wheel } = import("./parts/regex");
    let { isMagic } = import("./garage/marks");
    console.log("${new Wheel().spokes()} ${isMagic(hex"010203")}");

```log
5 true
```
