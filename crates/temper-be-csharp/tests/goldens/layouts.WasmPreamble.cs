using System;
using System.Globalization;
using TemperLang.Core;
using TemperLang.Std.Binary;

namespace Layouts;

internal class WasmPreamble
{
    private readonly byte[] magic;
    private readonly long version;

    public static int ByteSize
    {
        get
        {
            return LayoutsGlobal.wasmPreambleByteSize;
        }
    }

    public WasmPreamble(byte[] magic, long version)
    {
        if (magic.Length != 4)
        {
            throw Core.Panic("WasmPreamble.magic needs length 4, not " + magic.Length.ToString(CultureInfo.InvariantCulture));
        }
        this.magic = magic;
        if (version < 0L || version > 4294967295L)
        {
            throw Core.Panic("value " + version.ToString(CultureInfo.InvariantCulture) + " out of range for u32");
        }
        this.version = version;
    }

    public byte[] Magic
    {
        get
        {
            return this.magic;
        }
    }

    public long Version
    {
        get
        {
            return this.version;
        }
    }

    public static void EncodeTo(WasmPreamble value, BytesBuilder @out)
    {
        BytesSupport.Append(@out, value.magic);
        BytesSupport.AppendU32Le(@out, value.version);
    }

    /// <exception cref="LayoutException">Where it fails with LayoutException.</exception>
    public static WasmPreamble Decode(byte[] bytes, int offset)
    {
        if (offset < 0)
        {
            throw Core.Panic(string.Create(CultureInfo.InvariantCulture, $"index {offset} out of bounds for length {bytes.Length}"));
        }
        if (bytes.Length - offset < 8)
        {
            throw new LayoutTruncated("WasmPreamble", offset, 8, offset < bytes.Length ? bytes.Length - offset : 0);
        }
        byte[] magic2 = BytesSupport.Slice(bytes, offset, offset + 4);
        long version2 = BytesSupport.GetU32Le(bytes, offset + 4);
        return new WasmPreamble(magic2, version2);
    }

    /// <exception cref="LayoutException">Where it fails with LayoutException.</exception>
    public static WasmPreamble DecodeExact(byte[] bytes)
    {
        if (bytes.Length > 8)
        {
            throw new LayoutExtraBytes("WasmPreamble", 8, bytes.Length);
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
