using System;
using System.Globalization;
using TemperLang.Core;
using TemperLang.Std.Binary;

namespace Layouts;

internal class Switch
{
    private readonly bool on;

    public static int ByteSize
    {
        get
        {
            return LayoutsGlobal.switchByteSize;
        }
    }

    public Switch(bool on)
    {
        this.on = on;
    }

    public bool On
    {
        get
        {
            return this.on;
        }
    }

    public static void EncodeTo(Switch value, BytesBuilder @out)
    {
        BytesSupport.AppendU8(@out, value.on ? 1 : 0);
    }

    /// <exception cref="LayoutException">Where it fails with LayoutException.</exception>
    public static Switch Decode(byte[] bytes, int offset)
    {
        if (offset < 0)
        {
            throw Core.Panic(string.Create(CultureInfo.InvariantCulture, $"index {offset} out of bounds for length {bytes.Length}"));
        }
        if (bytes.Length - offset < 1)
        {
            throw new LayoutTruncated("Switch", offset, 1, offset < bytes.Length ? bytes.Length - offset : 0);
        }
        int @byte = BytesSupport.Get(bytes, offset);
        if (@byte > 1)
        {
            throw new LayoutBadBoolean("Switch", "on", offset);
        }
        bool on2 = @byte == 1;
        return new Switch(on2);
    }

    /// <exception cref="LayoutException">Where it fails with LayoutException.</exception>
    public static Switch DecodeExact(byte[] bytes)
    {
        if (bytes.Length > 1)
        {
            throw new LayoutExtraBytes("Switch", 1, bytes.Length);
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
