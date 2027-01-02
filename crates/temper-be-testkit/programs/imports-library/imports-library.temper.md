# Imports a library

Imports another library by its name, `modules`, and one of its modules
by its path there; a library's tests import std's `testing` the same way.
And from `renamed`, exports whose names backends' namings change, each
spelled as `renamed`'s own naming spelled it.

    let { sum } = import("modules");
    let { twice, base } = import("modules/helpers");

    export let both(n: Int): Int { sum(n) + twice(n) + base }

    console.log("both ${both(2).toString()}");

Another library's class's `@operator("==")` method, which `==` calls,
with a nullable side too.

    let { Ratio, ratioOf } = import("modules/core");
    let third = new Ratio(1, 3);
    console.log("ratio ${third == new Ratio(3, 9)} ${ratioOf(2, 6) == third} ${ratioOf(1, 0) == third}");

Another library's `@fun` interface, as a parameter's type here.

    let { Rule, applied } = import("modules/helpers");
    export let viaRule(rule: Rule): Int { applied(rule, 1) }
    let ruledBy = viaRule { (x: Int): Int => x * 5 };
    console.log("viaRule ${ruledBy.toString()}");

And where nothing here names it: locals of `ruleOf`'s results, alone
and in a list, whose types backends write by its name there.

    let { ruleOf } = import("modules/helpers");
    let added = ruleOf(2);
    let rules = [added, ruleOf(3)];
    console.log("ruleOf ${added(1).toString()} ${applied(rules[1], 1).toString()}");

`modules`' `Applies` and `On<Mapper<String, String>>`, whose methods
that library fixed in different forms, joined in one class here, by
one method, and called through each and the class; `On` again,
through `modules`' interfaces that extend it, `Again` redeclaring its
method and `Plainly` not; and `Steps`, whose form `modules`' `Paired`
fixed.

    let { Again, Applies, On, Plainly, Steps } = import("modules");
    let { viaAgain, viaApplies, viaOn, viaPlainly, viaSteps } = import("modules");
    export class Joined(public s: String) extends Applies, On<Mapper<String, String>> {
      public apply(f: Mapper<String, String>): String { "${f(s)}j" }
    }
    export class Chained(public s: String) extends Again, Applies {
      public apply(f: Mapper<String, String>): String { "${f(s)}c" }
    }
    export class Plain(public s: String) extends Plainly {
      public apply(f: Mapper<String, String>): String { "${f(s)}p" }
    }
    export class OnlySteps(public s: String) extends Steps {
      public apply(f: Mapper<String, String>): String { "${f(s)}o" }
    }

    let doubled: Mapper<String, String> = fn (x: String): String { "${x}d" };
    let joined = new Joined("b");
    let fived = joined.apply { (x: String): String => "${x}5" };
    console.log("joined ${viaApplies(joined)} ${viaOn(joined, doubled)} ${joined.apply(doubled)} ${fived}");
    let chained = new Chained("c");
    console.log("chained ${viaAgain(chained)} ${viaApplies(chained)} ${viaOn(chained, doubled)} ${chained.apply(doubled)}");
    let plain = new Plain("p");
    console.log("plainly ${viaPlainly(plain)} ${viaOn(plain, doubled)} ${plain.apply(doubled)}");
    let onlySteps = new OnlySteps("o");
    console.log("steps ${viaSteps(onlySteps)} ${onlySteps.apply(doubled)}");

A class here that implements another library's interface: a getter,
once as a property and once as a method, and a setter.

    let { Tank, filled } = import("modules/helpers");
    class Barrel(public name: String, public size: Int, public var level: Int) extends Tank {
      public drain(): Int { level -= 1; level }
    }
    class Drum() extends Tank {
      private var held: Int = 0;
      public get name(): String { "d" }
      public get size(): Int { 5 }
      public get level(): Int { held }
      public set level(newLevel: Int): Void { held = newLevel; }
      public drain(): Int { 0 }
    }
    console.log("filled ${filled(new Barrel("b", 8, 0)).toString()} ${filled(new Drum()).toString()}");

    let { lambda, native, Checked, Builtins } = import("renamed");
    let checked = new Checked(lambda(native));
    console.log(
      "renamed ${checked.delete().toString()} ${checked.local.toString()} ${checked.end.toString()}"
    );
    let b = new Builtins(4);
    console.log(
      "builtins ${b.hash.toString()} ${b.get(1).toString()} ${b.set(3).toString()} ${b.map(5).toString()} ${b.format()} ${b.int.toString()} ${b.later().toString()}"
    );
    console.log(b.print());

A spread of another library's `@data` class, which C++ builds by its
`make`, as it does any class of another library's.

    let { Spot } = import("modules/state");
    let far = { ...new Spot(3, 4), x: 9 };
    console.log("spot far ${far.x} ${far.y}");

```log
hello, helpers from deep
hello, modules from deep
sum 17
share 3 42
own, state 1 engine 4 parts 5
calls 0
calls now 3
ruled 7
true true true
paired a2 at at a5
spot 1 5 t - c 4
diesel 2 parts 2 state 3
5 true
both 29
ratio true true false
viaRule 5
ruleOf 3 4
joined b1j bdj bdj b5j
chained c3c c1c cdc cdc
plainly p4p pdp pdp
steps o2o odo
filled 14 5
renamed 6 5 3
builtins 4 5 6 6 #4 40 41
print 7
spot far 9 4
```
