using System;

namespace Spreads;

internal abstract class SizeException : Exception
{
    private protected SizeException(Exception? cause)
        : base(null, cause)
    {
    }
}
