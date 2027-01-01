package enums;

import enums.link.LinkStep;
import java.util.List;
import java.util.logging.Logger;
import temper.core.Core;
import temper.core.Core.Console;
import temper.core.Nullable;

public final class EnumsGlobal {
    private EnumsGlobal() {}

    static String say(Described d) {
        return d.describe();
    }

    static String act(LinkStep a) {
        if (a.eq(LinkStep.getWait()) || a.eq(LinkStep.getSendTest())) {
            return "keep " + a.name;
        } else if (a.eq(LinkStep.getClose())) {
            return "close";
        } else {
            throw new AssertionError("panic");
        }
    }

    static String local() {
        return Side.Left.name + " " + Side.Right.ordinal;
    }

    static {
        Console console = Core.getConsole(Logger.getLogger("enums"));
        List<Level> levels = List.<Level>of(Level.getHigh(), Level.getLow());
        console.log(Core.listJoinObj(levels, " ", l -> l.name + "=" + l.ordinal));
        console.log(Core.listGet(levels, 1).eq(Level.getLow()) + " " + Core.listGet(levels, 0).eq(Level.getLow()) + " " + !Core.listGet(levels, 0).eq(Level.getLow()));
        console.log(say(Level.getLow()) + ", " + say(Level.getLow().next()) + ", " + say(Level.getMiddle().next()));
        console.log(act(LinkStep.getSendTest()) + " " + act(LinkStep.getClose()) + " " + LinkStep.getClose().isEnds() + " " + LinkStep.getWait().isEnds());
        @Nullable LinkStep found = LinkStep.fromCode(1);
        @Nullable LinkStep missing = LinkStep.fromCode(9);
        console.log((found != null ? found.name : "?") + " " + (missing == null));
        console.log(Word.None.name + " " + Word.Default.ordinal + " " + Word.True.eq(Word.Self) + " " + local());
        console.log(Boolean.toString(Gear.Park.eq(Gear.Drive)));
    }
}
