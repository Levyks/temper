package layouts;

import temper.core.Core;
import temper.core.Core.BytesBuilder;
import temper.std.binary.LayoutException;
import temper.std.binary.LayoutExtraBytes;
import temper.std.binary.LayoutTruncated;

final class After {
    public final int n;
    public static final int byteSize = 2;

    public After(int n) {
        if (n < 0 || n > 65535) {
            throw new AssertionError("value " + n + " out of range for u16");
        }
        this.n = n;
    }

    public static void encodeTo(After value, BytesBuilder out) {
        Core.bytesBuilderAppendU16Be(out, value.n);
    }

    public static After decode(byte[] bytes, int offset) throws LayoutException {
        if (offset < 0) {
            throw new AssertionError("index " + offset + " out of bounds for length " + Core.bytesLength(bytes));
        }
        if (Core.bytesLength(bytes) - offset < 2) {
            throw new LayoutTruncated("After", offset, 2, offset < Core.bytesLength(bytes) ? Core.bytesLength(bytes) - offset : 0);
        }
        int n2 = Core.bytesGetU16Be(bytes, offset);
        return new After(n2);
    }

    public static After decodeExact(byte[] bytes) throws LayoutException {
        if (Core.bytesLength(bytes) > 2) {
            throw new LayoutExtraBytes("After", 2, Core.bytesLength(bytes));
        }
        return decode(bytes, 0);
    }

    public byte[] encode() {
        BytesBuilder out = Core.bytesBuilderConstructor();
        encodeTo(this, out);
        return Core.bytesBuilderToBytes(out);
    }

    public int getN() {
        return this.n;
    }
}
