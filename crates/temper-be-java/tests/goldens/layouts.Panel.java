package layouts;

import java.util.ArrayList;
import java.util.List;
import temper.core.Core;
import temper.core.Core.BytesBuilder;
import temper.core.Nullable;
import temper.std.binary.LayoutException;
import temper.std.binary.LayoutExtraBytes;
import temper.std.binary.LayoutTruncated;

final class Panel {
    public final int id;
    public final List<Switch> switches;
    public static int byteSize;

    public Panel(int id, List<Switch> switches) {
        if (id < 0 || id > 255) {
            throw new AssertionError("value " + id + " out of range for u8");
        }
        this.id = id;
        if (switches.size() != 2) {
            throw new AssertionError("Panel.switches needs length 2, not " + switches.size());
        }
        this.switches = switches;
    }

    public static void encodeTo(Panel value, BytesBuilder out) {
        Core.bytesBuilderAppendU8(out, value.id);
        List<Switch> list = value.switches;
        int length = list.size();
        int i = 0;
        while (i < length) {
            Switch e = Core.listGet(list, i);
            i = i + 1;
            Switch.encodeTo(e, out);
        }
    }

    public static Panel decode(byte[] bytes, int offset) throws LayoutException {
        if (offset < 0) {
            throw new AssertionError("index " + offset + " out of bounds for length " + Core.bytesLength(bytes));
        }
        if (Core.bytesLength(bytes) - offset < Panel.byteSize) {
            throw new LayoutTruncated("Panel", offset, Panel.byteSize, offset < Core.bytesLength(bytes) ? Core.bytesLength(bytes) - offset : 0);
        }
        int id2 = Core.bytesGet(bytes, offset);
        List<Switch> switchesBuilder = new ArrayList<>();
        int i2 = 0;
        while (i2 < 2) {
            Switch item = Switch.decode(bytes, offset + 1 + i2 * Switch.byteSize);
            switchesBuilder.add(item);
            i2 = i2 + 1;
        }
        List<Switch> switches2 = List.copyOf(switchesBuilder);
        return new Panel(id2, switches2);
    }

    public static Panel decodeExact(byte[] bytes) throws LayoutException {
        if (Core.bytesLength(bytes) > Panel.byteSize) {
            throw new LayoutExtraBytes("Panel", Panel.byteSize, Core.bytesLength(bytes));
        }
        return decode(bytes, 0);
    }

    public byte[] encode() {
        BytesBuilder out = Core.bytesBuilderConstructor();
        encodeTo(this, out);
        return Core.bytesBuilderToBytes(out);
    }

    public int getId() {
        return this.id;
    }

    public List<Switch> getSwitches() {
        return this.switches;
    }

    static {
        LayoutsGlobal.initStatics();
    }

    public static final class Builder {
        int id;
        boolean id__set;

        public Builder id(int id) {
            id__set = true;
            this.id = id;
            return this;
        }

        @Nullable List<Switch> switches;

        public Builder switches(List<Switch> switches) {
            this.switches = switches;
            return this;
        }

        public Panel build() {
            if (!id__set || switches == null) {
                StringBuilder _message = new StringBuilder("Missing required fields:");
                if (!id__set) {
                    _message.append(" id");
                }
                if (switches == null) {
                    _message.append(" switches");
                }
                throw new IllegalStateException(_message.toString());
            }
            return new Panel(id, switches);
        }
    }
}
