using System;
using TemperLang.Core;

namespace Modules.Garage.Marks;

public static class MarksGlobal
{
    public static readonly byte[] Magic;

    public static bool IsMagic(byte[] bytes)
    {
        return BytesSupport.Eq(bytes, Magic);
    }

    static MarksGlobal()
    {
        byte[] bytes = Convert.FromHexString("010203");
        Magic = bytes;
    }
}
