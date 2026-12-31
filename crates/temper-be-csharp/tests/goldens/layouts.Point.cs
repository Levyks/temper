using System;
using System.Globalization;
using TemperLang.Core;
using TemperLang.Std.Binary;

namespace Layouts;

internal class Point
{
    private readonly int x;
    private readonly int y;

    public static int ByteSize
    {
        get
        {
            return LayoutsGlobal.pointByteSize;
        }
    }

    public Point(int x, int y)
    {
        if (x < -32768 || x > 32767)
        {
            throw Core.Panic("value " + x.ToString(CultureInfo.InvariantCulture) + " out of range for i16");
        }
        this.x = x;
        if (y < -32768 || y > 32767)
        {
            throw Core.Panic("value " + y.ToString(CultureInfo.InvariantCulture) + " out of range for i16");
        }
        this.y = y;
    }

    public int X
    {
        get
        {
            return this.x;
        }
    }

    public int Y
    {
        get
        {
            return this.y;
        }
    }

    public static void EncodeTo(Point value, BytesBuilder @out)
    {
        BytesSupport.AppendI16Le(@out, value.x);
        BytesSupport.AppendI16Le(@out, value.y);
    }

    /// <exception cref="LayoutException">Where it fails with LayoutException.</exception>
    public static Point Decode(byte[] bytes, int offset)
    {
        if (offset < 0)
        {
            throw Core.Panic(string.Create(CultureInfo.InvariantCulture, $"index {offset} out of bounds for length {bytes.Length}"));
        }
        if (bytes.Length - offset < 4)
        {
            throw new LayoutTruncated("Point", offset, 4, offset < bytes.Length ? bytes.Length - offset : 0);
        }
        int x2 = BytesSupport.GetI16Le(bytes, offset);
        int y2 = BytesSupport.GetI16Le(bytes, offset + 2);
        return new Point(x2, y2);
    }

    /// <exception cref="LayoutException">Where it fails with LayoutException.</exception>
    public static Point DecodeExact(byte[] bytes)
    {
        if (bytes.Length > 4)
        {
            throw new LayoutExtraBytes("Point", 4, bytes.Length);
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
