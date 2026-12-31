using System.Globalization;
using TemperLang.Core;

namespace PanicCausesUncaughtPanicWithAMessage;

public static class PanicCausesUncaughtPanicWithAMessageGlobal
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

    internal static int Stop(string why)
    {
        throw Core.Panic("stopped: " + why);
    }

    static PanicCausesUncaughtPanicWithAMessageGlobal()
    {
        ILoggingConsole console = Support.Logging.LoggingConsoleFactory.CreateConsole("PanicCausesUncaughtPanicWithAMessage");
        console.Log("before");
        int t1;
        try
        {
            t1 = Positive(3);
        }
        catch (NotPositive)
        {
            t1 = 0;
        }
        console.Log("after " + Stop(t1.ToString(CultureInfo.InvariantCulture) + " reasons").ToString(CultureInfo.InvariantCulture));
    }
}
