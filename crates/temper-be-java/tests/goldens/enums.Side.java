package enums;

final class Side {
    public final int ordinal;
    public final String name;
    public static final Side Left = new Side(0, "Left");
    public static final Side Right = new Side(1, "Right");

    Side(int ordinal, String name) {
        this.ordinal = ordinal;
        this.name = name;
    }

    public boolean eq(Side other) {
        return this.ordinal == other.ordinal;
    }

    public int getOrdinal() {
        return this.ordinal;
    }

    public String getName() {
        return this.name;
    }
}
