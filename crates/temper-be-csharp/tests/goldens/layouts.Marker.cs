using System;
using System.Globalization;
using TemperLang.Core;
using TemperLang.Std.Binary;

namespace Layouts;

internal class Marker
{
    public static int ByteSize
    {
        get
        {
            return LayoutsGlobal.markerByteSize;
        }
    }

    public Marker()
    {
    }

    public static void EncodeTo(Marker value, BytesBuilder @out)
    {
    }

    /// <exception cref="LayoutException">Where it fails with LayoutException.</exception>
    public static Marker Decode(byte[] bytes, int offset)
    {
        if (offset < 0)
        {
            throw Core.Panic(string.Create(CultureInfo.InvariantCulture, $"index {offset} out of bounds for length {bytes.Length}"));
        }
        if (bytes.Length - offset < 0)
        {
            throw new LayoutTruncated("Marker", offset, 0, offset < bytes.Length ? bytes.Length - offset : 0);
        }
        return new Marker();
    }

    /// <exception cref="LayoutException">Where it fails with LayoutException.</exception>
    public static Marker DecodeExact(byte[] bytes)
    {
        if (bytes.Length > 0)
        {
            throw new LayoutExtraBytes("Marker", 0, bytes.Length);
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
