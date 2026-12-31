package enums;

final class Word {
    public final int ordinal;
    public final String name;
    public static final Word None = new Word(0, "None");
    public static final Word Default = new Word(1, "Default");
    public static final Word True = new Word(2, "True");
    public static final Word Self = new Word(3, "Self");

    Word(int ordinal, String name) {
        this.ordinal = ordinal;
        this.name = name;
    }

    public boolean eq(Word other) {
        return this.ordinal == other.ordinal;
    }

    public int getOrdinal() {
        return this.ordinal;
    }

    public String getName() {
        return this.name;
    }
}
