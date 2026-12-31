using System;
using System.Collections.Generic;
using System.Globalization;
using TemperLang.Core;
using TemperLang.Std.Binary;

namespace Layouts;

internal class Padded
{
    private readonly IReadOnlyList<bool> flags;

    public static int ByteSize
    {
        get
        {
            return LayoutsGlobal.paddedByteSize;
        }
    }

    public Padded(IReadOnlyList<bool> flags)
    {
        if (flags.Count != 2)
        {
            throw Core.Panic("Padded.flags needs length 2, not " + flags.Count.ToString(CultureInfo.InvariantCulture));
        }
        this.flags = flags;
    }

    public IReadOnlyList<bool> Flags
    {
        get
        {
            return this.flags;
        }
    }

    public static void EncodeTo(Padded value, BytesBuilder @out)
    {
        {
            int i = 0;
            while (i < 3)
            {
                BytesSupport.AppendU8(@out, 0);
                i = i + 1;
            }
        }
        {
            IReadOnlyList<bool> list = value.flags;
            int length = list.Count;
            int i = 0;
            while (i < length)
            {
                bool e = Listed.Get(list, i);
                i = i + 1;
                BytesSupport.AppendU8(@out, e ? 1 : 0);
            }
        }
        {
            int i = 0;
            while (i < 2)
            {
                BytesSupport.AppendU8(@out, 0);
                i = i + 1;
            }
        }
    }

    /// <exception cref="LayoutException">Where it fails with LayoutException.</exception>
    public static Padded Decode(byte[] bytes, int offset)
    {
        if (offset < 0)
        {
            throw Core.Panic(string.Create(CultureInfo.InvariantCulture, $"index {offset} out of bounds for length {bytes.Length}"));
        }
        if (bytes.Length - offset < 7)
        {
            throw new LayoutTruncated("Padded", offset, 7, offset < bytes.Length ? bytes.Length - offset : 0);
        }
        int i2 = 0;
        while (i2 < 3)
        {
            if (BytesSupport.Get(bytes, offset + i2) != 0)
            {
                throw new LayoutBadPadding("Padded", "flags", offset + i2);
            }
            i2 = i2 + 1;
        }
        IList<bool> flagsBuilder = new List<bool>();
        int i3 = 0;
        while (i3 < 2)
        {
            int @byte = BytesSupport.Get(bytes, offset + 3 + i3 * 1);
            if (@byte > 1)
            {
                throw new LayoutBadBoolean("Padded", "flags", offset + 3 + i3 * 1);
            }
            bool item = @byte == 1;
            flagsBuilder.Add(item);
            i3 = i3 + 1;
        }
        IReadOnlyList<bool> flags2 = Listed.ToReadOnlyList(flagsBuilder);
        return new Padded(flags2);
    }

    /// <exception cref="LayoutException">Where it fails with LayoutException.</exception>
    public static Padded DecodeExact(byte[] bytes)
    {
        if (bytes.Length > 7)
        {
            throw new LayoutExtraBytes("Padded", 7, bytes.Length);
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
