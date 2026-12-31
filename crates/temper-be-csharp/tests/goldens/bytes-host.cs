using System;
using System.Collections.Generic;
using System.Globalization;
using System.Text;
using TemperLang.Core;

namespace BytesHost;

public static class BytesHostGlobal
{
    internal static volatile byte[] kept;
    internal static volatile IReadOnlyList<byte[]> keptList;

    internal static string ToHex(byte[] b)
    {
        StringBuilder @out = new StringBuilder();
        int i = 0;
        while (i < b.Length)
        {
            int v = BytesSupport.Get(b, i);
            if (v < 16)
            {
                @out.Append('0');
            }
            @out.Append(Core.ConvertToString(v, 16));
            i = i + 1;
        }
        return @out.ToString();
    }

    internal static void KeepInner(byte[] data)
    {
        kept = data;
    }

    public static void Keep(byte[] data)
    {
        KeepInner(BytesSupport.Copy(data));
    }

    internal static void KeepMaybeInner(byte[]? data)
    {
        if (data != null)
        {
            kept = data;
        }
    }

    public static void KeepMaybe(byte[]? data)
    {
        KeepMaybeInner(data == null ? null : BytesSupport.Copy(data));
    }

    internal static byte[] HeldInner()
    {
        return kept;
    }

    public static byte[] Held()
    {
        return BytesSupport.Copy(HeldInner());
    }

    internal static byte[]? HeldIfInner(bool present)
    {
        if (present)
        {
            return kept;
        }
        else
        {
            return null;
        }
    }

    public static byte[]? HeldIf(bool present)
    {
        byte[]? value = HeldIfInner(present);
        return value == null ? null : BytesSupport.Copy(value);
    }

    public static string HeldHex()
    {
        return ToHex(kept);
    }

    public static byte[] Same(byte[] data)
    {
        return data;
    }

    public static string Decoded(byte[] data)
    {
        string strict;
        try
        {
            strict = BytesSupport.FromUtf8(data);
        }
        catch (InvalidUtf8)
        {
            strict = "invalid";
        }
        return strict + " " + BytesSupport.FromUtf8Lossy(data);
    }

    internal static void KeepAllInner(IReadOnlyList<byte[]> parts)
    {
        keptList = parts;
    }

    public static void KeepAll(IReadOnlyList<byte[]> parts)
    {
        KeepAllInner(Listed.Map(parts, (byte[] element) => BytesSupport.Copy(element)));
    }

    public static string KeptAllHex()
    {
        return Listed.Join(keptList, ",", (byte[] b) => ToHex(b));
    }

    public static void Feed(ISink sink)
    {
        sink.Take(BytesSupport.Copy(kept));
    }

    internal static int Counted(int one)
    {
        int n = 0;
        int next()
        {
            n = n + 1;
            return n;
        }
        return n + Core.Div(next(), one);
    }

    internal static int Thrown()
    {
        int n = 0;
        int next()
        {
            n = n + 1;
            if (n > 9)
            {
                throw new TooMany();
            }
            return n;
        }
        int int32 = n;
        int t1;
        try
        {
            t1 = next();
        }
        catch (CountException)
        {
            t1 = 0;
        }
        return int32 + t1;
    }

    static BytesHostGlobal()
    {
        ILoggingConsole console = Support.Logging.LoggingConsoleFactory.CreateConsole("BytesHost");
        byte[] bytes = Convert.FromHexString("0102");
        kept = BytesSupport.ToBytes(BytesSupport.NewBuilder());
        keptList = Listed.CreateReadOnlyList<byte[]>();
        KeepInner(bytes);
        Box box = new Box(HeldInner());
        string @string = HeldHex() + " " + box.Hex() + " ";
        byte[]? subject = HeldIfInner(true);
        console.Log(@string + (subject == null ? box.BytesInner : subject).Length.ToString(CultureInfo.InvariantCulture));
        console.Log(Counted(1).ToString(CultureInfo.InvariantCulture));
        console.Log(Thrown().ToString(CultureInfo.InvariantCulture));
    }
}
