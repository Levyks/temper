using System;

namespace Spreads;

internal sealed class Negative : SizeException
{
    public Negative(Exception? cause = null)
        : base(cause)
    {
    }

    public override string Message
    {
        get
        {
            return "negative";
        }
    }
}
