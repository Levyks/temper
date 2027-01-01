package enums;

final class Gear {
    public final int ordinal;
    public final String name;
    public static final Gear Park = new Gear(0, "Park");
    public static final Gear Drive = new Gear(1, "Drive");

    Gear(int ordinal, String name) {
        this.ordinal = ordinal;
        this.name = name;
    }

    public boolean eq(Gear other) {
        return this.ordinal == other.ordinal;
    }

    public int getOrdinal() {
        return this.ordinal;
    }

    public String getName() {
        return this.name;
    }
}
