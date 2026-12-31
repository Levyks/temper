using System;

namespace PanicCausesPanicWithAMessageInOrelse;

internal abstract class Problem : Exception
{
    private protected Problem(Exception? cause)
        : base(null, cause)
    {
    }
}
