package layouts;

import temper.core.Core;
import temper.core.Core.BytesBuilder;
import temper.core.Nullable;
import temper.std.binary.LayoutException;
import temper.std.binary.LayoutExtraBytes;
import temper.std.binary.LayoutTruncated;

final class Before {
    public final int tag;
    public final After after;
    public static int byteSize;

    public Before(int tag, After after) {
        if (tag < 0 || tag > 255) {
            throw new AssertionError("value " + tag + " out of range for u8");
        }
        this.tag = tag;
        this.after = after;
    }

    public static void encodeTo(Before value, BytesBuilder out) {
        Core.bytesBuilderAppendU8(out, value.tag);
        After.encodeTo(value.after, out);
    }

    public static Before decode(byte[] bytes, int offset) throws LayoutException {
        if (offset < 0) {
            throw new AssertionError("index " + offset + " out of bounds for length " + Core.bytesLength(bytes));
        }
        if (Core.bytesLength(bytes) - offset < Before.byteSize) {
            throw new LayoutTruncated("Before", offset, Before.byteSize, offset < Core.bytesLength(bytes) ? Core.bytesLength(bytes) - offset : 0);
        }
        int tag2 = Core.bytesGet(bytes, offset);
        After after2 = After.decode(bytes, offset + 1);
        return new Before(tag2, after2);
    }

    public static Before decodeExact(byte[] bytes) throws LayoutException {
        if (Core.bytesLength(bytes) > Before.byteSize) {
            throw new LayoutExtraBytes("Before", Before.byteSize, Core.bytesLength(bytes));
        }
        return decode(bytes, 0);
    }

    public byte[] encode() {
        BytesBuilder out = Core.bytesBuilderConstructor();
        encodeTo(this, out);
        return Core.bytesBuilderToBytes(out);
    }

    public int getTag() {
        return this.tag;
    }

    public After getAfter() {
        return this.after;
    }

    static {
        LayoutsGlobal.initStatics();
    }

    public static final class Builder {
        int tag;
        boolean tag__set;

        public Builder tag(int tag) {
            tag__set = true;
            this.tag = tag;
            return this;
        }

        @Nullable After after;

        public Builder after(After after) {
            this.after = after;
            return this;
        }

        public Before build() {
            if (!tag__set || after == null) {
                StringBuilder _message = new StringBuilder("Missing required fields:");
                if (!tag__set) {
                    _message.append(" tag");
                }
                if (after == null) {
                    _message.append(" after");
                }
                throw new IllegalStateException(_message.toString());
            }
            return new Before(tag, after);
        }
    }
}
