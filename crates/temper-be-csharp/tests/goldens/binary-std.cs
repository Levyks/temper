using System;
using System.Collections.Generic;
using System.Globalization;
using System.Text;
using TemperLang.Core;
using TemperLang.Std.Binary;

namespace BinaryStd;

public static class BinaryStdGlobal
{
    internal static byte[] BytesOf(IReadOnlyList<int> values)
    {
        BytesBuilder b = BytesSupport.NewBuilder();
        int length = values.Count;
        int i = 0;
        while (i < length)
        {
            int v = Listed.Get(values, i);
            i = i + 1;
            BytesSupport.AppendU8(b, v);
        }
        return BytesSupport.ToBytes(b);
    }

    internal static string HexError(string text)
    {
        try
        {
            return BinaryGlobal.ToHex(BinaryGlobal.FromHex(text));
        }
        catch (BinaryException e)
        {
            return e.Message;
        }
    }

    internal static string Base64_Error(string text)
    {
        try
        {
            return BinaryGlobal.ToHex(BinaryGlobal.FromBase64(text));
        }
        catch (BinaryException e)
        {
            return e.Message;
        }
    }

    static BinaryStdGlobal()
    {
        ILoggingConsole console = Support.Logging.LoggingConsoleFactory.CreateConsole("BinaryStd");
        {
            int n = 0;
            while (n <= 6)
            {
                byte[] bytes = BytesSupport.Slice(BytesSupport.ToUtf8("foobar"), 0, n);
                string base64 = BinaryGlobal.ToBase64(bytes);
                byte[] back;
                try
                {
                    back = BinaryGlobal.FromBase64(base64);
                }
                catch (BinaryException)
                {
                    back = BytesOf(Listed.CreateReadOnlyList<int>(238));
                }
                string digits = BinaryGlobal.ToHex(bytes);
                byte[] again;
                try
                {
                    again = BinaryGlobal.FromHex(digits);
                }
                catch (BinaryException)
                {
                    again = BytesOf(Listed.CreateReadOnlyList<int>(238));
                }
                console.Log("[" + base64 + "] [" + digits + "] " + (BytesSupport.Eq(back, bytes) ? "true" : "false") + " " + (BytesSupport.Eq(again, bytes) ? "true" : "false"));
                n = n + 1;
            }
        }
        byte[] foobar = BytesSupport.ToUtf8("foobar");
        byte[] upper;
        try
        {
            upper = BinaryGlobal.FromHex("666F6F626172");
        }
        catch (BinaryException)
        {
            upper = BytesOf(Listed.CreateReadOnlyList<int>());
        }
        console.Log(BytesSupport.Eq(upper, foobar) ? "true" : "false");
        IReadOnlyList<string> list = Listed.CreateReadOnlyList<string>("Zm9v YmFy", "Zg=", "Zg===", "Zm9vYg==Zg==", "Zh==", "Zm8_", "Z");
        int length = list.Count;
        int i3 = 0;
        while (i3 < length)
        {
            string text = Listed.Get(list, i3);
            i3 = i3 + 1;
            byte[] t1;
            try
            {
                t1 = BinaryGlobal.FromBase64(text);
            }
            catch (BinaryException)
            {
                t1 = BytesOf(Listed.CreateReadOnlyList<int>());
            }
            console.Log(text + ": " + t1.Length.ToString(CultureInfo.InvariantCulture));
        }
        byte[] ff = BytesOf(Listed.CreateReadOnlyList<int>(255, 254));
        byte[] urlDecoded;
        try
        {
            urlDecoded = BinaryGlobal.FromBase64_Url("__4");
        }
        catch (BinaryException)
        {
            urlDecoded = BytesOf(Listed.CreateReadOnlyList<int>());
        }
        byte[] urlPadded;
        try
        {
            urlPadded = BinaryGlobal.FromBase64_Url("__4=");
        }
        catch (BinaryException)
        {
            urlPadded = BytesOf(Listed.CreateReadOnlyList<int>());
        }
        console.Log(BinaryGlobal.ToBase64(ff) + " " + BinaryGlobal.ToBase64_Url(ff) + " " + BinaryGlobal.ToHex(urlDecoded) + " " + urlPadded.Length.ToString(CultureInfo.InvariantCulture));
        byte[] odd;
        try
        {
            odd = BinaryGlobal.FromHex("abc");
        }
        catch (BinaryException)
        {
            odd = BytesOf(Listed.CreateReadOnlyList<int>());
        }
        byte[] spaced;
        try
        {
            spaced = BinaryGlobal.FromHex("ab cd");
        }
        catch (BinaryException)
        {
            spaced = BytesOf(Listed.CreateReadOnlyList<int>());
        }
        byte[] mixed;
        try
        {
            mixed = BinaryGlobal.FromHex("ABcd");
        }
        catch (BinaryException)
        {
            mixed = BytesOf(Listed.CreateReadOnlyList<int>());
        }
        console.Log(string.Create(CultureInfo.InvariantCulture, $"{odd.Length} {spaced.Length} {BinaryGlobal.ToHex(mixed)}"));
        BytesBuilder @out = BytesSupport.NewBuilder();
        BinaryGlobal.AppendUleb128(@out, 624485L);
        BinaryGlobal.AppendUleb128(@out, 150L);
        BinaryGlobal.AppendUleb128(@out, -1L);
        IReadOnlyList<long> list2 = Listed.CreateReadOnlyList<long>(0L, -1L, 1L, -2L, 2147483647L, -2147483648L);
        int length2 = list2.Count;
        int i4 = 0;
        while (i4 < length2)
        {
            long v = Listed.Get(list2, i4);
            i4 = i4 + 1;
            BinaryGlobal.AppendZigzag(@out, v);
        }
        byte[] varints = BytesSupport.ToBytes(@out);
        console.Log(BinaryGlobal.ToHex(varints));
        BytesReader reader = new BytesReader(varints);
        long t2;
        try
        {
            t2 = reader.ReadUleb128();
        }
        catch (BinaryException)
        {
            t2 = -9L;
        }
        string value = t2.ToString(CultureInfo.InvariantCulture) + " ";
        long t3;
        try
        {
            t3 = reader.ReadUleb128();
        }
        catch (BinaryException)
        {
            t3 = -9L;
        }
        string @string = value + t3.ToString(CultureInfo.InvariantCulture) + " ";
        long t4;
        try
        {
            t4 = reader.ReadUleb128();
        }
        catch (BinaryException)
        {
            t4 = -9L;
        }
        console.Log(@string + BinaryGlobal.ToUnsignedString(t4) + " " + reader.Position.ToString(CultureInfo.InvariantCulture));
        StringBuilder zigzags = new StringBuilder();
        int i = 0;
        while (i < 6)
        {
            long t5;
            try
            {
                t5 = reader.ReadZigzag();
            }
            catch (BinaryException)
            {
                t5 = -9L;
            }
            zigzags.Append(" " + t5.ToString(CultureInfo.InvariantCulture));
            i = i + 1;
        }
        console.Log("zigzag:" + zigzags.ToString() + " " + reader.Remaining.ToString(CultureInfo.InvariantCulture));
        console.Log(string.Create(CultureInfo.InvariantCulture, $"{BinaryGlobal.ZigzagEncode(2147483647L)} {BinaryGlobal.ZigzagEncode(-2147483648L)} {BinaryGlobal.ZigzagDecode(4294967295L)}"));
        BytesBuilder sixtyFiveBits = BytesSupport.NewBuilder();
        int i2 = 0;
        while (i2 < 9)
        {
            BytesSupport.AppendU8(sixtyFiveBits, 128);
            i2 = i2 + 1;
        }
        BytesSupport.AppendU8(sixtyFiveBits, 2);
        BytesReader tooLong = new BytesReader(BytesSupport.ToBytes(sixtyFiveBits));
        BytesReader truncated = new BytesReader(BytesOf(Listed.CreateReadOnlyList<int>(1, 229, 142)), 1);
        long t6;
        try
        {
            t6 = tooLong.ReadUleb128();
        }
        catch (BinaryException)
        {
            t6 = -9L;
        }
        string @string2 = string.Create(CultureInfo.InvariantCulture, $"{t6} {tooLong.Position} ");
        long t7;
        try
        {
            t7 = truncated.ReadUleb128();
        }
        catch (BinaryException)
        {
            t7 = -9L;
        }
        console.Log(string.Create(CultureInfo.InvariantCulture, $"{@string2}{t7} {truncated.Position}"));
        BytesReader r = new BytesReader(BytesOf(Listed.CreateReadOnlyList<int>(1, 2, 3, 4, 5)));
        int t8;
        try
        {
            t8 = r.ReadU16_Be();
        }
        catch (Truncated)
        {
            t8 = -1;
        }
        string @string5 = t8.ToString(CultureInfo.InvariantCulture) + " ";
        int t9;
        try
        {
            t9 = r.ReadU16_Le();
        }
        catch (Truncated)
        {
            t9 = -1;
        }
        string @string4 = @string5 + t9.ToString(CultureInfo.InvariantCulture) + " ";
        int t10;
        try
        {
            t10 = r.ReadU16_Be();
        }
        catch (Truncated)
        {
            t10 = -1;
        }
        string @string3 = string.Create(CultureInfo.InvariantCulture, $"{@string4}{t10} {r.Position} {r.Remaining} ");
        byte[] t11;
        try
        {
            t11 = r.ReadBytes(1);
        }
        catch (Truncated)
        {
            t11 = BytesOf(Listed.CreateReadOnlyList<int>());
        }
        console.Log(@string3 + BinaryGlobal.ToHex(t11) + " " + r.Remaining.ToString(CultureInfo.InvariantCulture));
        BytesReader past = new BytesReader(BytesOf(Listed.CreateReadOnlyList<int>(1)), 5);
        int t12;
        try
        {
            t12 = past.ReadU8();
        }
        catch (Truncated)
        {
            t12 = -1;
        }
        console.Log(string.Create(CultureInfo.InvariantCulture, $"{t12} {past.Position} {past.Remaining}"));
        console.Log("abc: " + HexError("abc"));
        console.Log("ab cd: " + HexError("ab cd"));
        IReadOnlyList<string> list3 = Listed.CreateReadOnlyList<string>("Zm9v YmFy", "Z", "Zg", "Zg=", "Zg===", "Zm9v=", "Zg==Zg==", "Zh==", "Zm9=");
        int length3 = list3.Count;
        int i5 = 0;
        while (i5 < length3)
        {
            string text2 = Listed.Get(list3, i5);
            i5 = i5 + 1;
            console.Log(text2 + ": " + Base64_Error(text2));
        }
        string t13;
        try
        {
            t13 = BinaryGlobal.ToHex(BinaryGlobal.FromBase64_Url("Zg=="));
        }
        catch (BinaryException e)
        {
            t13 = e.Message;
        }
        console.Log("Zg== as URL: " + t13);
        BytesReader @short = new BytesReader(BytesOf(Listed.CreateReadOnlyList<int>(1, 2, 3, 128)));
        int before;
        try
        {
            before = @short.ReadU8();
        }
        catch (Truncated failure)
        {
            throw Core.Panic("panic", failure);
        }
        string reading;
        try
        {
            reading = @short.ReadU32_Be().ToString(CultureInfo.InvariantCulture);
        }
        catch (Truncated e2)
        {
            reading = string.Create(CultureInfo.InvariantCulture, $"{e2.Message}, {e2.Needed} - {e2.Available}");
        }
        console.Log(reading + ", at " + @short.Position.ToString(CultureInfo.InvariantCulture));
        try
        {
            @short.Skip(2);
        }
        catch (Truncated failure2)
        {
            throw Core.Panic("panic", failure2);
        }
        string varint;
        try
        {
            varint = @short.ReadUleb128().ToString(CultureInfo.InvariantCulture);
        }
        catch (BinaryException e3)
        {
            varint = e3 is Truncated ? "cut short: " + ((Truncated)e3).Message : e3.Message;
        }
        console.Log(varint + ", at " + @short.Position.ToString(CultureInfo.InvariantCulture));
        string t14;
        try
        {
            t14 = tooLong.ReadZigzag().ToString(CultureInfo.InvariantCulture);
        }
        catch (BinaryException e4)
        {
            t14 = e4.Message;
        }
        console.Log(t14 + ", at " + tooLong.Position.ToString(CultureInfo.InvariantCulture));
        string t15;
        try
        {
            t15 = past.ReadU8().ToString(CultureInfo.InvariantCulture);
        }
        catch (Truncated e5)
        {
            t15 = e5.Message;
        }
        console.Log(t15);
        console.Log(string.Create(CultureInfo.InvariantCulture, $"{BinaryGlobal.ToUnsignedString(-1L)} {BinaryGlobal.CompareUnsigned(-1L, 1L)} {BinaryGlobal.CompareUnsigned(1L, -1L)} {BinaryGlobal.CompareUnsigned(-2L, -2L)}"));
        long tenth = BinaryGlobal.DivUnsigned(-1L, 10L);
        long lastDigit = BinaryGlobal.RemUnsigned(-1L, 10L);
        long byHuge = BinaryGlobal.DivUnsigned(-1L, -2L);
        long smallByHuge = BinaryGlobal.DivUnsigned(5L, -2L);
        console.Log(string.Create(CultureInfo.InvariantCulture, $"{tenth} {lastDigit} {byHuge} {smallByHuge}"));
        IReadOnlyList<int> edges = Listed.CreateReadOnlyList<int>(0, 1, 2, 9, 10, 65535, 65536, 2147483646, 2147483647, -2147483648, -2147483647, -10, -2, -1);
        int pairs = 0;
        int wrong = 0;
        int length4 = edges.Count;
        int i6 = 0;
        while (i6 < length4)
        {
            int a = Listed.Get(edges, i6);
            i6 = i6 + 1;
            int length5 = edges.Count;
            int i7 = 0;
            while (i7 < length5)
            {
                int b = Listed.Get(edges, i7);
                i7 = i7 + 1;
                long wideA = BinaryGlobal.ToUnsigned64(a);
                long wideB = BinaryGlobal.ToUnsigned64(b);
                int order = wideA < wideB ? -1 : wideA > wideB ? 1 : 0;
                if (BinaryGlobal.CompareUnsigned32(a, b) != order)
                {
                    wrong = wrong + 1;
                }
                if (b != 0)
                {
                    int quotient = BinaryGlobal.DivUnsigned32(a, b);
                    int rest = BinaryGlobal.RemUnsigned32(a, b);
                    if (BinaryGlobal.ToUnsigned64(quotient) != Core.Div(wideA, wideB))
                    {
                        wrong = wrong + 1;
                    }
                    if (BinaryGlobal.ToUnsigned64(rest) != Core.Mod(wideA, wideB))
                    {
                        wrong = wrong + 1;
                    }
                }
                pairs = pairs + 1;
            }
        }
        console.Log(string.Create(CultureInfo.InvariantCulture, $"{pairs} pairs, {wrong} wrong"));
        string shown = Listed.Join(edges, " ", (int n) => BinaryGlobal.ToUnsignedString32(n));
        console.Log(shown);
        console.Log(string.Create(CultureInfo.InvariantCulture, $"{BinaryGlobal.DivUnsigned32(-1, 10)} {BinaryGlobal.RemUnsigned32(-1, 10)} {BinaryGlobal.DivUnsigned32(-1, -2)} {BinaryGlobal.DivUnsigned32(5, -2)} {BinaryGlobal.ToUnsigned64(-2147483648)}"));
    }
}
