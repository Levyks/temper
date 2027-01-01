# Enums

An `enum` is a class with a static value for each of its names, each
with an `ordinal` and a `name`, equal only to itself. This module
imports one, with members of its own, and declares others: one that
extends an interface, one whose values are words that target languages
reserve, one inside a function, and one whose names nothing reads.

    let { LinkStep } = import("./link");

    export interface Described { public describe(): String; }

    export enum Level extends Described {
      Low, Middle, High;

      public next(): Level {
        when (this) {
          Level.Low -> Level.Middle;
          else -> Level.High;
        }
      }
      public describe(): String { "level ${name}" }
    }

    enum Word { None, Default, True, Self }

    let say(d: Described): String { d.describe() }

    let act(a: LinkStep): String {
      when (a) {
        LinkStep.Wait, LinkStep.SendTest -> "keep ${a.name}";
        LinkStep.Close -> "close";
        else -> panic();
      }
    }

    let local(): String {
      enum Side { Left, Right }
      "${Side.Left.name} ${Side.Right.ordinal}"
    }

    enum Gear { Park, Drive }

    let levels: List<Level> = [Level.High, Level.Low];
    console.log(levels.join(" ") { l => "${l.name}=${l.ordinal}" });
    console.log("${levels[1] == Level.Low} ${levels[0] == Level.Low} ${levels[0] != Level.Low}");
    console.log("${say(Level.Low)}, ${say(Level.Low.next())}, ${say(Level.Middle.next())}");
    console.log("${act(LinkStep.SendTest)} ${act(LinkStep.Close)} ${LinkStep.Close.ends} ${LinkStep.Wait.ends}");

    let found = LinkStep.fromCode(1);
    let missing = LinkStep.fromCode(9);
    console.log("${if (found != null) { found.name } else { "?" }} ${missing == null}");
    console.log("${Word.None.name} ${Word.Default.ordinal} ${Word.True == Word.Self} ${local()}");
    console.log("${Gear.Park == Gear.Drive}");

```log
High=2 Low=0
true false true
level Low, level Middle, level High
keep SendTest close true false
SendTest true
None 1 false Left 1
false
```
