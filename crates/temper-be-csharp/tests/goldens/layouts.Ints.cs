using System;
using System.Globalization;
using TemperLang.Core;
using TemperLang.Std.Binary;

namespace Layouts;

internal class Ints
{
    private readonly int a;
    private readonly int b;
    private readonly int c;
    private readonly int d;
    private readonly int e;
    private readonly int f;
    private readonly long g;
    private readonly long h;

    public static int ByteSize
    {
        get
        {
            return LayoutsGlobal.intsByteSize;
        }
    }

    public Ints(int a, int b, int c, int d, int e, int f, long g, long h)
    {
        if (a < 0 || a > 255)
        {
            throw Core.Panic("value " + a.ToString(CultureInfo.InvariantCulture) + " out of range for u8");
        }
        this.a = a;
        if (b < -128 || b > 127)
        {
            throw Core.Panic("value " + b.ToString(CultureInfo.InvariantCulture) + " out of range for i8");
        }
        this.b = b;
        if (c < 0 || c > 65535)
        {
            throw Core.Panic("value " + c.ToString(CultureInfo.InvariantCulture) + " out of range for u16");
        }
        this.c = c;
        if (d < -32768 || d > 32767)
        {
            throw Core.Panic("value " + d.ToString(CultureInfo.InvariantCulture) + " out of range for i16");
        }
        this.d = d;
        this.e = e;
        this.f = f;
        if (g < 0L || g > 4294967295L)
        {
            throw Core.Panic("value " + g.ToString(CultureInfo.InvariantCulture) + " out of range for u32");
        }
        this.g = g;
        if (h < 0L || h > 4294967295L)
        {
            throw Core.Panic("value " + h.ToString(CultureInfo.InvariantCulture) + " out of range for u32");
        }
        this.h = h;
    }

    public int A
    {
        get
        {
            return this.a;
        }
    }

    public int B
    {
        get
        {
            return this.b;
        }
    }

    public int C
    {
        get
        {
            return this.c;
        }
    }

    public int D
    {
        get
        {
            return this.d;
        }
    }

    public int E
    {
        get
        {
            return this.e;
        }
    }

    public int F
    {
        get
        {
            return this.f;
        }
    }

    public long G
    {
        get
        {
            return this.g;
        }
    }

    public long H
    {
        get
        {
            return this.h;
        }
    }

    public static void EncodeTo(Ints value, BytesBuilder @out)
    {
        BytesSupport.AppendU8(@out, value.a);
        BytesSupport.AppendI8(@out, value.b);
        BytesSupport.AppendU16Be(@out, value.c);
        BytesSupport.AppendI16Le(@out, value.d);
        BytesSupport.AppendI32Be(@out, value.e);
        BytesSupport.AppendI32Le(@out, value.f);
        BytesSupport.AppendU32Be(@out, value.g);
        BytesSupport.AppendU32Le(@out, value.h);
    }

    /// <exception cref="LayoutException">Where it fails with LayoutException.</exception>
    public static Ints Decode(byte[] bytes, int offset)
    {
        if (offset < 0)
        {
            throw Core.Panic(string.Create(CultureInfo.InvariantCulture, $"index {offset} out of bounds for length {bytes.Length}"));
        }
        if (bytes.Length - offset < 22)
        {
            throw new LayoutTruncated("Ints", offset, 22, offset < bytes.Length ? bytes.Length - offset : 0);
        }
        int a2 = BytesSupport.Get(bytes, offset);
        int b2 = BytesSupport.GetI8(bytes, offset + 1);
        int c2 = BytesSupport.GetU16Be(bytes, offset + 2);
        int d2 = BytesSupport.GetI16Le(bytes, offset + 4);
        int e2 = BytesSupport.GetI32Be(bytes, offset + 6);
        int f2 = BytesSupport.GetI32Le(bytes, offset + 10);
        long g2 = BytesSupport.GetU32Be(bytes, offset + 14);
        long h2 = BytesSupport.GetU32Le(bytes, offset + 18);
        return new Ints(a2, b2, c2, d2, e2, f2, g2, h2);
    }

    /// <exception cref="LayoutException">Where it fails with LayoutException.</exception>
    public static Ints DecodeExact(byte[] bytes)
    {
        if (bytes.Length > 22)
        {
            throw new LayoutExtraBytes("Ints", 22, bytes.Length);
        }
        return Decode(bytes, 0);
    }

    public byte[] Encode()
    {
        BytesBuilder @out = BytesSupport.NewBuilder();
        EncodeTo(this, @out);
        return BytesSupport.ToBytes(@out);
    }
}
