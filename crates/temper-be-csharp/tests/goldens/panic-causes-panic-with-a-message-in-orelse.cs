using System.Globalization;
using TemperLang.Core;

namespace PanicCausesPanicWithAMessageInOrelse;

public static class PanicCausesPanicWithAMessageInOrelseGlobal
{
    /// <exception cref="NotPositive">Where it fails with NotPositive.</exception>
    internal static int Positive(int n)
    {
        if (n <= 0)
        {
            throw new NotPositive(n);
        }
        return n;
    }

    internal static int Checked(int n)
    {
        try
        {
            return Positive(n);
        }
        catch (NotPositive failure)
        {
            throw Core.Panic("bad count " + n.ToString(CultureInfo.InvariantCulture), failure);
        }
    }

    static PanicCausesPanicWithAMessageInOrelseGlobal()
    {
        ILoggingConsole console = Support.Logging.LoggingConsoleFactory.CreateConsole("PanicCausesPanicWithAMessageInOrelse");
        console.Log("before");
        console.Log("after " + Checked(-4).ToString(CultureInfo.InvariantCulture));
    }
}
