package layouts;

import temper.core.Core;
import temper.core.Core.BytesBuilder;
import temper.std.binary.LayoutException;
import temper.std.binary.LayoutExtraBytes;
import temper.std.binary.LayoutTruncated;

final class Marker {
    public static final int byteSize = 0;

    public Marker() {}

    public static void encodeTo(Marker value, BytesBuilder out) {}

    public static Marker decode(byte[] bytes, int offset) throws LayoutException {
        if (offset < 0) {
            throw new AssertionError("index " + offset + " out of bounds for length " + Core.bytesLength(bytes));
        }
        if (Core.bytesLength(bytes) - offset < 0) {
            throw new LayoutTruncated("Marker", offset, 0, offset < Core.bytesLength(bytes) ? Core.bytesLength(bytes) - offset : 0);
        }
        return new Marker();
    }

    public static Marker decodeExact(byte[] bytes) throws LayoutException {
        if (Core.bytesLength(bytes) > 0) {
            throw new LayoutExtraBytes("Marker", 0, Core.bytesLength(bytes));
        }
        return decode(bytes, 0);
    }

    public byte[] encode() {
        BytesBuilder out = Core.bytesBuilderConstructor();
        encodeTo(this, out);
        return Core.bytesBuilderToBytes(out);
    }
}
