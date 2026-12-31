using System;

namespace TestAsync;

internal abstract class PortException : Exception
{
    private protected PortException(Exception? cause)
        : base(null, cause)
    {
    }
}
