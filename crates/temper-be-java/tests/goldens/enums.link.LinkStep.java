package enums.link;

import temper.core.Nullable;

public final class LinkStep {
    public final int ordinal;
    public final String name;
    private static final LinkStep Wait = new LinkStep(0, "Wait");
    private static final LinkStep SendTest = new LinkStep(1, "SendTest");
    private static final LinkStep Close = new LinkStep(2, "Close");

    LinkStep(int ordinal, String name) {
        this.ordinal = ordinal;
        this.name = name;
    }

    public boolean eq(LinkStep other) {
        return this.ordinal == other.ordinal;
    }

    public boolean isEnds() {
        return this.eq(LinkStep.Close);
    }

    public static @Nullable LinkStep fromCode(int code) {
        if (code == 0) {
            return LinkStep.Wait;
        } else if (code == 1) {
            return LinkStep.SendTest;
        } else if (code == 2) {
            return LinkStep.Close;
        } else {
            return null;
        }
    }

    public int getOrdinal() {
        return this.ordinal;
    }

    public String getName() {
        return this.name;
    }

    public static LinkStep getWait() {
        return LinkStep.Wait;
    }

    public static LinkStep getSendTest() {
        return LinkStep.SendTest;
    }

    public static LinkStep getClose() {
        return LinkStep.Close;
    }
}
