using System;

namespace BytesHost;

internal abstract class CountException : Exception
{
    private protected CountException(Exception? cause)
        : base(null, cause)
    {
    }
}
