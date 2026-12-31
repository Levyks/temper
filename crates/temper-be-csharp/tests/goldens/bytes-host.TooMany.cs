using System;

namespace BytesHost;

internal sealed class TooMany : CountException
{
    public TooMany(Exception? cause = null)
        : base(cause)
    {
    }

    public override string Message
    {
        get
        {
            return "too many";
        }
    }
}
