package enums;

public final class Level implements Described {
    public final int ordinal;
    public final String name;
    private static final Level Low = new Level(0, "Low");
    private static final Level Middle = new Level(1, "Middle");
    private static final Level High = new Level(2, "High");

    Level(int ordinal, String name) {
        this.ordinal = ordinal;
        this.name = name;
    }

    public boolean eq(Level other) {
        return this.ordinal == other.ordinal;
    }

    public Level next() {
        Level subject = this;
        if (subject.eq(Level.Low)) {
            return Level.Middle;
        } else {
            return Level.High;
        }
    }

    public String describe() {
        return "level " + this.name;
    }

    public int getOrdinal() {
        return this.ordinal;
    }

    public String getName() {
        return this.name;
    }

    public static Level getLow() {
        return Level.Low;
    }

    public static Level getMiddle() {
        return Level.Middle;
    }

    public static Level getHigh() {
        return Level.High;
    }
}
