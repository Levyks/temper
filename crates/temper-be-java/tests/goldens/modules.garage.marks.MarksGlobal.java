package modules.garage.marks;

import temper.core.Core;

public final class MarksGlobal {
    private MarksGlobal() {}

    public static final byte[] magic;

    public static boolean isMagic(byte[] bytes) {
        return Core.bytesEq(bytes, magic);
    }

    static {
        byte[] bytes = new byte[] { 1, 2, 3 };
        magic = bytes;
    }
}
