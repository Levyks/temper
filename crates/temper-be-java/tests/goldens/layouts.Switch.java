package layouts;

import temper.core.Core;
import temper.core.Core.BytesBuilder;
import temper.std.binary.LayoutBadBoolean;
import temper.std.binary.LayoutException;
import temper.std.binary.LayoutExtraBytes;
import temper.std.binary.LayoutTruncated;

final class Switch {
    public final boolean on;
    public static final int byteSize = 1;

    public Switch(boolean on) {
        this.on = on;
    }

    public static void encodeTo(Switch value, BytesBuilder out) {
        Core.bytesBuilderAppendU8(out, value.on ? 1 : 0);
    }

    public static Switch decode(byte[] bytes, int offset) throws LayoutException {
        if (offset < 0) {
            throw new AssertionError("index " + offset + " out of bounds for length " + Core.bytesLength(bytes));
        }
        if (Core.bytesLength(bytes) - offset < 1) {
            throw new LayoutTruncated("Switch", offset, 1, offset < Core.bytesLength(bytes) ? Core.bytesLength(bytes) - offset : 0);
        }
        int byte_ = Core.bytesGet(bytes, offset);
        if (byte_ > 1) {
            throw new LayoutBadBoolean("Switch", "on", offset);
        }
        boolean on2 = byte_ == 1;
        return new Switch(on2);
    }

    public static Switch decodeExact(byte[] bytes) throws LayoutException {
        if (Core.bytesLength(bytes) > 1) {
            throw new LayoutExtraBytes("Switch", 1, Core.bytesLength(bytes));
        }
        return decode(bytes, 0);
    }

    public byte[] encode() {
        BytesBuilder out = Core.bytesBuilderConstructor();
        encodeTo(this, out);
        return Core.bytesBuilderToBytes(out);
    }

    public boolean isOn() {
        return this.on;
    }
}
