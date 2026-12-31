using System;
using System.Collections.Generic;
using System.Globalization;
using TemperLang.Core;
using TemperLang.Std.Binary;

namespace Layouts;

internal class Panel
{
    private readonly int id;
    private readonly IReadOnlyList<Switch> switches;

    public static int ByteSize
    {
        get
        {
            return LayoutsGlobal.panelByteSize;
        }
    }

    public Panel(int id, IReadOnlyList<Switch> switches)
    {
        if (id < 0 || id > 255)
        {
            throw Core.Panic("value " + id.ToString(CultureInfo.InvariantCulture) + " out of range for u8");
        }
        this.id = id;
        if (switches.Count != 2)
        {
            throw Core.Panic("Panel.switches needs length 2, not " + switches.Count.ToString(CultureInfo.InvariantCulture));
        }
        this.switches = switches;
    }

    public int Id
    {
        get
        {
            return this.id;
        }
    }

    public IReadOnlyList<Switch> Switches
    {
        get
        {
            return this.switches;
        }
    }

    public static void EncodeTo(Panel value, BytesBuilder @out)
    {
        BytesSupport.AppendU8(@out, value.id);
        IReadOnlyList<Switch> list = value.switches;
        int length = list.Count;
        int i = 0;
        while (i < length)
        {
            Switch e = Listed.Get(list, i);
            i = i + 1;
            Switch.EncodeTo(e, @out);
        }
    }

    /// <exception cref="LayoutException">Where it fails with LayoutException.</exception>
    public static Panel Decode(byte[] bytes, int offset)
    {
        if (offset < 0)
        {
            throw Core.Panic(string.Create(CultureInfo.InvariantCulture, $"index {offset} out of bounds for length {bytes.Length}"));
        }
        if (bytes.Length - offset < Panel.ByteSize)
        {
            throw new LayoutTruncated("Panel", offset, Panel.ByteSize, offset < bytes.Length ? bytes.Length - offset : 0);
        }
        int id2 = BytesSupport.Get(bytes, offset);
        IList<Switch> switchesBuilder = new List<Switch>();
        int i2 = 0;
        while (i2 < 2)
        {
            Switch item = Switch.Decode(bytes, offset + 1 + i2 * Switch.ByteSize);
            switchesBuilder.Add(item);
            i2 = i2 + 1;
        }
        IReadOnlyList<Switch> switches2 = Listed.ToReadOnlyList(switchesBuilder);
        return new Panel(id2, switches2);
    }

    /// <exception cref="LayoutException">Where it fails with LayoutException.</exception>
    public static Panel DecodeExact(byte[] bytes)
    {
        if (bytes.Length > Panel.ByteSize)
        {
            throw new LayoutExtraBytes("Panel", Panel.ByteSize, bytes.Length);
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
