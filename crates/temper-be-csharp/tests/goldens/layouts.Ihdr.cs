using System;
using System.Globalization;
using TemperLang.Core;
using TemperLang.Std.Binary;

namespace Layouts;

internal class Ihdr
{
    private readonly long width;
    private readonly long height;
    private readonly int bitDepth;
    private readonly int colorType;
    private readonly int compressionMethod;
    private readonly int filterMethod;
    private readonly int interlaceMethod;

    public static int ByteSize
    {
        get
        {
            return LayoutsGlobal.ihdrByteSize;
        }
    }

    public Ihdr(long width, long height, int bitDepth, int colorType, int compressionMethod, int filterMethod, int interlaceMethod)
    {
        if (width < 0L || width > 4294967295L)
        {
            throw Core.Panic("value " + width.ToString(CultureInfo.InvariantCulture) + " out of range for u32");
        }
        this.width = width;
        if (height < 0L || height > 4294967295L)
        {
            throw Core.Panic("value " + height.ToString(CultureInfo.InvariantCulture) + " out of range for u32");
        }
        this.height = height;
        if (bitDepth < 0 || bitDepth > 255)
        {
            throw Core.Panic("value " + bitDepth.ToString(CultureInfo.InvariantCulture) + " out of range for u8");
        }
        this.bitDepth = bitDepth;
        if (colorType < 0 || colorType > 255)
        {
            throw Core.Panic("value " + colorType.ToString(CultureInfo.InvariantCulture) + " out of range for u8");
        }
        this.colorType = colorType;
        if (compressionMethod < 0 || compressionMethod > 255)
        {
            throw Core.Panic("value " + compressionMethod.ToString(CultureInfo.InvariantCulture) + " out of range for u8");
        }
        this.compressionMethod = compressionMethod;
        if (filterMethod < 0 || filterMethod > 255)
        {
            throw Core.Panic("value " + filterMethod.ToString(CultureInfo.InvariantCulture) + " out of range for u8");
        }
        this.filterMethod = filterMethod;
        if (interlaceMethod < 0 || interlaceMethod > 255)
        {
            throw Core.Panic("value " + interlaceMethod.ToString(CultureInfo.InvariantCulture) + " out of range for u8");
        }
        this.interlaceMethod = interlaceMethod;
    }

    public long Width
    {
        get
        {
            return this.width;
        }
    }

    public long Height
    {
        get
        {
            return this.height;
        }
    }

    public int BitDepth
    {
        get
        {
            return this.bitDepth;
        }
    }

    public int ColorType
    {
        get
        {
            return this.colorType;
        }
    }

    public int CompressionMethod
    {
        get
        {
            return this.compressionMethod;
        }
    }

    public int FilterMethod
    {
        get
        {
            return this.filterMethod;
        }
    }

    public int InterlaceMethod
    {
        get
        {
            return this.interlaceMethod;
        }
    }

    public static void EncodeTo(Ihdr value, BytesBuilder @out)
    {
        BytesSupport.AppendU32Be(@out, value.width);
        BytesSupport.AppendU32Be(@out, value.height);
        BytesSupport.AppendU8(@out, value.bitDepth);
        BytesSupport.AppendU8(@out, value.colorType);
        BytesSupport.AppendU8(@out, value.compressionMethod);
        BytesSupport.AppendU8(@out, value.filterMethod);
        BytesSupport.AppendU8(@out, value.interlaceMethod);
    }

    /// <exception cref="LayoutException">Where it fails with LayoutException.</exception>
    public static Ihdr Decode(byte[] bytes, int offset)
    {
        if (offset < 0)
        {
            throw Core.Panic(string.Create(CultureInfo.InvariantCulture, $"index {offset} out of bounds for length {bytes.Length}"));
        }
        if (bytes.Length - offset < 13)
        {
            throw new LayoutTruncated("Ihdr", offset, 13, offset < bytes.Length ? bytes.Length - offset : 0);
        }
        long width2 = BytesSupport.GetU32Be(bytes, offset);
        long height2 = BytesSupport.GetU32Be(bytes, offset + 4);
        int bitDepth2 = BytesSupport.Get(bytes, offset + 8);
        int colorType2 = BytesSupport.Get(bytes, offset + 9);
        int compressionMethod2 = BytesSupport.Get(bytes, offset + 10);
        int filterMethod2 = BytesSupport.Get(bytes, offset + 11);
        int interlaceMethod2 = BytesSupport.Get(bytes, offset + 12);
        return new Ihdr(width2, height2, bitDepth2, colorType2, compressionMethod2, filterMethod2, interlaceMethod2);
    }

    /// <exception cref="LayoutException">Where it fails with LayoutException.</exception>
    public static Ihdr DecodeExact(byte[] bytes)
    {
        if (bytes.Length > 13)
        {
            throw new LayoutExtraBytes("Ihdr", 13, bytes.Length);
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
