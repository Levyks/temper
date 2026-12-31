package binary_std;

import java.util.List;
import java.util.logging.Logger;
import temper.core.Core;
import temper.core.Core.BytesBuilder;
import temper.core.Core.Console;
import temper.std.binary.BinaryException;
import temper.std.binary.BinaryGlobal;
import temper.std.binary.BytesReader;
import temper.std.binary.Truncated;

public final class BinaryStdGlobal {
    private BinaryStdGlobal() {}

    static byte[] bytesOf(List<Integer> values) {
        BytesBuilder b = Core.bytesBuilderConstructor();
        int length = values.size();
        int i = 0;
        while (i < length) {
            int v = Core.listGet(values, i);
            i = i + 1;
            Core.bytesBuilderAppendU8(b, v);
        }
        return Core.bytesBuilderToBytes(b);
    }

    static String hexError(String text) {
        try {
            return BinaryGlobal.toHex(BinaryGlobal.fromHex(text));
        } catch (BinaryException e) {
            return Core.errorMessage(e);
        }
    }

    static String base64Error(String text) {
        try {
            return BinaryGlobal.toHex(BinaryGlobal.fromBase64(text));
        } catch (BinaryException e) {
            return Core.errorMessage(e);
        }
    }

    static {
        Console console = Core.getConsole(Logger.getLogger("binary_std"));
        {
            int n = 0;
            while (n <= 6) {
                byte[] bytes = Core.bytesSlice(Core.stringToUtf8("foobar"), 0, n);
                String base64 = BinaryGlobal.toBase64(bytes);
                byte[] back;
                try {
                    back = BinaryGlobal.fromBase64(base64);
                } catch (BinaryException ignored) {
                    back = bytesOf(List.<Integer>of(238));
                }
                String digits = BinaryGlobal.toHex(bytes);
                byte[] again;
                try {
                    again = BinaryGlobal.fromHex(digits);
                } catch (BinaryException ignored2) {
                    again = bytesOf(List.<Integer>of(238));
                }
                console.log("[" + base64 + "] [" + digits + "] " + Core.bytesEq(back, bytes) + " " + Core.bytesEq(again, bytes));
                n = n + 1;
            }
        }
        byte[] foobar = Core.stringToUtf8("foobar");
        byte[] upper;
        try {
            upper = BinaryGlobal.fromHex("666F6F626172");
        } catch (BinaryException ignored3) {
            upper = bytesOf(List.<Integer>of());
        }
        console.log(Boolean.toString(Core.bytesEq(upper, foobar)));
        List<String> list = List.<String>of("Zm9v YmFy", "Zg=", "Zg===", "Zm9vYg==Zg==", "Zh==", "Zm8_", "Z");
        int length = list.size();
        int i3 = 0;
        while (i3 < length) {
            String text = Core.listGet(list, i3);
            i3 = i3 + 1;
            String t = text + ": ";
            byte[] t2;
            try {
                t2 = BinaryGlobal.fromBase64(text);
            } catch (BinaryException ignored4) {
                t2 = bytesOf(List.<Integer>of());
            }
            console.log(t + Core.bytesLength(t2));
        }
        byte[] ff = bytesOf(List.<Integer>of(255, 254));
        byte[] urlDecoded;
        try {
            urlDecoded = BinaryGlobal.fromBase64Url("__4");
        } catch (BinaryException ignored5) {
            urlDecoded = bytesOf(List.<Integer>of());
        }
        byte[] urlPadded;
        try {
            urlPadded = BinaryGlobal.fromBase64Url("__4=");
        } catch (BinaryException ignored6) {
            urlPadded = bytesOf(List.<Integer>of());
        }
        console.log(BinaryGlobal.toBase64(ff) + " " + BinaryGlobal.toBase64Url(ff) + " " + BinaryGlobal.toHex(urlDecoded) + " " + Core.bytesLength(urlPadded));
        byte[] odd;
        try {
            odd = BinaryGlobal.fromHex("abc");
        } catch (BinaryException ignored7) {
            odd = bytesOf(List.<Integer>of());
        }
        byte[] spaced;
        try {
            spaced = BinaryGlobal.fromHex("ab cd");
        } catch (BinaryException ignored8) {
            spaced = bytesOf(List.<Integer>of());
        }
        byte[] mixed;
        try {
            mixed = BinaryGlobal.fromHex("ABcd");
        } catch (BinaryException ignored9) {
            mixed = bytesOf(List.<Integer>of());
        }
        console.log(Core.bytesLength(odd) + " " + Core.bytesLength(spaced) + " " + BinaryGlobal.toHex(mixed));
        BytesBuilder out = Core.bytesBuilderConstructor();
        BinaryGlobal.appendUleb128(out, 624485L);
        BinaryGlobal.appendUleb128(out, 150L);
        BinaryGlobal.appendUleb128(out, -1L);
        List<Long> list2 = List.<Long>of(0L, -1L, 1L, -2L, 2147483647L, -2147483648L);
        int length2 = list2.size();
        int i4 = 0;
        while (i4 < length2) {
            long v = Core.listGet(list2, i4);
            i4 = i4 + 1;
            BinaryGlobal.appendZigzag(out, v);
        }
        byte[] varints = Core.bytesBuilderToBytes(out);
        console.log(BinaryGlobal.toHex(varints));
        BytesReader reader = new BytesReader(varints);
        long t3;
        try {
            t3 = reader.readUleb128();
        } catch (BinaryException ignored10) {
            t3 = -9L;
        }
        String t4 = Long.toString(t3) + " ";
        long t5;
        try {
            t5 = reader.readUleb128();
        } catch (BinaryException ignored11) {
            t5 = -9L;
        }
        String t6 = t4 + Long.toString(t5) + " ";
        long t7;
        try {
            t7 = reader.readUleb128();
        } catch (BinaryException ignored12) {
            t7 = -9L;
        }
        console.log(t6 + BinaryGlobal.toUnsignedString(t7) + " " + reader.getPosition());
        StringBuilder zigzags = new StringBuilder();
        int i = 0;
        while (i < 6) {
            long t8;
            try {
                t8 = reader.readZigzag();
            } catch (BinaryException ignored13) {
                t8 = -9L;
            }
            zigzags.append(" " + Long.toString(t8));
            i = i + 1;
        }
        console.log("zigzag:" + zigzags.toString() + " " + reader.getRemaining());
        console.log(Long.toString(BinaryGlobal.zigzagEncode(2147483647L)) + " " + Long.toString(BinaryGlobal.zigzagEncode(-2147483648L)) + " " + Long.toString(BinaryGlobal.zigzagDecode(4294967295L)));
        BytesBuilder sixtyFiveBits = Core.bytesBuilderConstructor();
        int i2 = 0;
        while (i2 < 9) {
            Core.bytesBuilderAppendU8(sixtyFiveBits, 128);
            i2 = i2 + 1;
        }
        Core.bytesBuilderAppendU8(sixtyFiveBits, 2);
        BytesReader tooLong = new BytesReader(Core.bytesBuilderToBytes(sixtyFiveBits));
        BytesReader truncated = new BytesReader(bytesOf(List.<Integer>of(1, 229, 142)), 1);
        long t9;
        try {
            t9 = tooLong.readUleb128();
        } catch (BinaryException ignored14) {
            t9 = -9L;
        }
        String t10 = Long.toString(t9) + " " + tooLong.getPosition() + " ";
        long t11;
        try {
            t11 = truncated.readUleb128();
        } catch (BinaryException ignored15) {
            t11 = -9L;
        }
        console.log(t10 + Long.toString(t11) + " " + truncated.getPosition());
        BytesReader r = new BytesReader(bytesOf(List.<Integer>of(1, 2, 3, 4, 5)));
        int t12;
        try {
            t12 = r.readU16Be();
        } catch (Truncated ignored16) {
            t12 = -1;
        }
        String t13 = t12 + " ";
        int t14;
        try {
            t14 = r.readU16Le();
        } catch (Truncated ignored17) {
            t14 = -1;
        }
        String t15 = t13 + t14 + " ";
        int t16;
        try {
            t16 = r.readU16Be();
        } catch (Truncated ignored18) {
            t16 = -1;
        }
        String t17 = t15 + t16 + " " + r.getPosition() + " " + r.getRemaining() + " ";
        byte[] t18;
        try {
            t18 = r.readBytes(1);
        } catch (Truncated ignored19) {
            t18 = bytesOf(List.<Integer>of());
        }
        console.log(t17 + BinaryGlobal.toHex(t18) + " " + r.getRemaining());
        BytesReader past = new BytesReader(bytesOf(List.<Integer>of(1)), 5);
        int t19;
        try {
            t19 = past.readU8();
        } catch (Truncated ignored20) {
            t19 = -1;
        }
        console.log(t19 + " " + past.getPosition() + " " + past.getRemaining());
        console.log("abc: " + hexError("abc"));
        console.log("ab cd: " + hexError("ab cd"));
        List<String> list3 = List.<String>of("Zm9v YmFy", "Z", "Zg", "Zg=", "Zg===", "Zm9v=", "Zg==Zg==", "Zh==", "Zm9=");
        int length3 = list3.size();
        int i5 = 0;
        while (i5 < length3) {
            String text2 = Core.listGet(list3, i5);
            i5 = i5 + 1;
            console.log(text2 + ": " + base64Error(text2));
        }
        String t20;
        try {
            t20 = BinaryGlobal.toHex(BinaryGlobal.fromBase64Url("Zg=="));
        } catch (BinaryException e) {
            t20 = Core.errorMessage(e);
        }
        console.log("Zg== as URL: " + t20);
        BytesReader short_ = new BytesReader(bytesOf(List.<Integer>of(1, 2, 3, 128)));
        int before;
        try {
            before = short_.readU8();
        } catch (Truncated failure) {
            throw new AssertionError("panic", failure);
        }
        String reading;
        try {
            reading = Long.toString(short_.readU32Be());
        } catch (Truncated e2) {
            reading = Core.errorMessage(e2) + ", " + e2.needed + " - " + e2.available;
        }
        console.log(reading + ", at " + short_.getPosition());
        try {
            short_.skip(2);
        } catch (Truncated failure2) {
            throw new AssertionError("panic", failure2);
        }
        String varint;
        try {
            varint = Long.toString(short_.readUleb128());
        } catch (BinaryException e3) {
            varint = e3 instanceof Truncated ? "cut short: " + Core.errorMessage((Truncated) e3) : Core.errorMessage(e3);
        }
        console.log(varint + ", at " + short_.getPosition());
        String t21;
        try {
            t21 = Long.toString(tooLong.readZigzag());
        } catch (BinaryException e4) {
            t21 = Core.errorMessage(e4);
        }
        console.log(t21 + ", at " + tooLong.getPosition());
        String t22;
        try {
            t22 = Integer.toString(past.readU8());
        } catch (Truncated e5) {
            t22 = Core.errorMessage(e5);
        }
        console.log(t22);
        console.log(BinaryGlobal.toUnsignedString(-1L) + " " + BinaryGlobal.compareUnsigned(-1L, 1L) + " " + BinaryGlobal.compareUnsigned(1L, -1L) + " " + BinaryGlobal.compareUnsigned(-2L, -2L));
        long tenth = BinaryGlobal.divUnsigned(-1L, 10L);
        long lastDigit = BinaryGlobal.remUnsigned(-1L, 10L);
        long byHuge = BinaryGlobal.divUnsigned(-1L, -2L);
        long smallByHuge = BinaryGlobal.divUnsigned(5L, -2L);
        console.log(Long.toString(tenth) + " " + Long.toString(lastDigit) + " " + Long.toString(byHuge) + " " + Long.toString(smallByHuge));
        List<Integer> edges = List.<Integer>of(0, 1, 2, 9, 10, 65535, 65536, 2147483646, 2147483647, -2147483648, -2147483647, -10, -2, -1);
        int pairs = 0;
        int wrong = 0;
        int length4 = edges.size();
        int i6 = 0;
        while (i6 < length4) {
            int a = Core.listGet(edges, i6);
            i6 = i6 + 1;
            int length5 = edges.size();
            int i7 = 0;
            while (i7 < length5) {
                int b = Core.listGet(edges, i7);
                i7 = i7 + 1;
                long wideA = BinaryGlobal.toUnsigned64(a);
                long wideB = BinaryGlobal.toUnsigned64(b);
                int order = wideA < wideB ? -1 : wideA > wideB ? 1 : 0;
                if (BinaryGlobal.compareUnsigned32(a, b) != order) {
                    wrong = wrong + 1;
                }
                if (b != 0) {
                    int quotient = BinaryGlobal.divUnsigned32(a, b);
                    int rest = BinaryGlobal.remUnsigned32(a, b);
                    if (BinaryGlobal.toUnsigned64(quotient) != Core.div(wideA, wideB)) {
                        wrong = wrong + 1;
                    }
                    if (BinaryGlobal.toUnsigned64(rest) != Core.mod(wideA, wideB)) {
                        wrong = wrong + 1;
                    }
                }
                pairs = pairs + 1;
            }
        }
        console.log(pairs + " pairs, " + wrong + " wrong");
        String shown = Core.listJoinInt(edges, " ", n -> BinaryGlobal.toUnsignedString32(n));
        console.log(shown);
        console.log(BinaryGlobal.divUnsigned32(-1, 10) + " " + BinaryGlobal.remUnsigned32(-1, 10) + " " + BinaryGlobal.divUnsigned32(-1, -2) + " " + BinaryGlobal.divUnsigned32(5, -2) + " " + Long.toString(BinaryGlobal.toUnsigned64(-2147483648)));
    }
}
