using System;
using System.Globalization;
using TemperLang.Core;
using TemperLang.Std.Binary;

namespace Layouts;

internal class After
{
    private readonly int n;

    public static int ByteSize
    {
        get
        {
            return LayoutsGlobal.afterByteSize;
        }
    }

    public After(int n)
    {
        if (n < 0 || n > 65535)
        {
            throw Core.Panic("value " + n.ToString(CultureInfo.InvariantCulture) + " out of range for u16");
        }
        this.n = n;
    }

    public int N
    {
        get
        {
            return this.n;
        }
    }

    public static void EncodeTo(After value, BytesBuilder @out)
    {
        BytesSupport.AppendU16Be(@out, value.n);
    }

    /// <exception cref="LayoutException">Where it fails with LayoutException.</exception>
    public static After Decode(byte[] bytes, int offset)
    {
        if (offset < 0)
        {
            throw Core.Panic(string.Create(CultureInfo.InvariantCulture, $"index {offset} out of bounds for length {bytes.Length}"));
        }
        if (bytes.Length - offset < 2)
        {
            throw new LayoutTruncated("After", offset, 2, offset < bytes.Length ? bytes.Length - offset : 0);
        }
        int n2 = BytesSupport.GetU16Be(bytes, offset);
        return new After(n2);
    }

    /// <exception cref="LayoutException">Where it fails with LayoutException.</exception>
    public static After DecodeExact(byte[] bytes)
    {
        if (bytes.Length > 2)
        {
            throw new LayoutExtraBytes("After", 2, bytes.Length);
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
