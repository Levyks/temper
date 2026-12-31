using System;
using System.Globalization;

namespace AsyncFunctions;

public sealed class Negative : AskException
{
    private readonly int n;

    public Negative(int n, Exception? cause = null)
        : base(cause)
    {
        this.n = n;
    }

    public int N
    {
        get
        {
            return this.n;
        }
    }

    public override string Message
    {
        get
        {
            return "negative (n: " + this.n.ToString(CultureInfo.InvariantCulture) + ")";
        }
    }
}
