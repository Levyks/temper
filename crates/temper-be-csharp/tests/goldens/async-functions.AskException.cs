using System;

namespace AsyncFunctions;

public abstract class AskException : Exception
{
    private protected AskException(Exception? cause)
        : base(null, cause)
    {
    }
}
