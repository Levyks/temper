using System.Collections.Generic;
using System.Globalization;
using TemperLang.Core;

namespace Nullables;

public static class NullablesGlobal
{
    internal static readonly ILoggingConsole console;

    public static string Describe(int? x)
    {
        if (x == null)
        {
            return "none";
        }
        return "some " + (x.Value + 1).ToString(CultureInfo.InvariantCulture);
    }

    public static string? FirstWord(string? s)
    {
        if (s != null && s != "")
        {
            return s;
        }
        else
        {
            return null;
        }
    }

    internal static bool Same(string? a, string? b)
    {
        return a == b;
    }

    internal static bool SameInt(int? a, int? b)
    {
        return a == b;
    }

    internal static int Parse(string s)
    {
        try
        {
            return Core.ToInt(s);
        }
        catch (ParseException)
        {
            return -1;
        }
    }

    internal static int Halved(string s, int d)
    {
        try
        {
            return Core.Div(Core.ToInt(s), d);
        }
        catch (ParseException)
        {
            return -1;
        }
    }

    /// <exception cref="Negative">Where it fails with Negative.</exception>
    internal static int Positive(int n)
    {
        if (n < 0)
        {
            throw new Negative(n);
        }
        return n;
    }

    internal static int Checked(int n)
    {
        try
        {
            return Positive(n);
        }
        catch (Negative failure)
        {
            throw Core.Panic("panic", failure);
        }
    }

    public static int Stops()
    {
        throw Core.Panic("panic");
    }

    internal static int OrZero(int? x)
    {
        if (x == null)
        {
            return 0;
        }
        else
        {
            return x.Value;
        }
    }

    internal static string Reason(int n, string? why)
    {
        try
        {
            Positive(n);
            return "ok";
        }
        catch (Negative)
        {
            return why == null ? "fails" : why;
        }
    }

    internal static void Varying()
    {
        int? maybe = null;
        console.Log(maybe == null ? "true" : "false");
        maybe = 3;
        console.Log(maybe != null ? "true" : "false");
    }

    internal static KeyValuePair<string, int>? PairIf(bool present)
    {
        if (present)
        {
            return new KeyValuePair<string, int>("k", 1);
        }
        else
        {
            return null;
        }
    }

    internal static int? EvenHalf(int n)
    {
        console.Log("halving " + n.ToString(CultureInfo.InvariantCulture));
        if (Core.ModSafe(n, 2) == 0)
        {
            return Core.DivSafe(n, 2);
        }
        else
        {
            return null;
        }
    }

    internal static int Both(int n)
    {
        EvenHalf(n);
        EvenHalf(n + 1);
        return n;
    }

    static NullablesGlobal()
    {
        console = Support.Logging.LoggingConsoleFactory.CreateConsole("Nullables");
        console.Log(Describe(null));
        console.Log(Describe(41));
        string? subject = FirstWord("hi");
        console.Log(subject == null ? "nothing" : subject);
        string? subject2 = FirstWord("");
        console.Log(subject2 == null ? "nothing" : subject2);
        console.Log((Same(null, null) ? "true" : "false") + " " + (Same("a", null) ? "true" : "false") + " " + (Same(null, "a") ? "true" : "false") + " " + (Same("a", "a") ? "true" : "false"));
        console.Log((SameInt(1, 2) ? "true" : "false") + " " + (SameInt(3, 3) ? "true" : "false") + " " + (SameInt(null, 3) ? "true" : "false"));
        console.Log(string.Create(CultureInfo.InvariantCulture, $"{Parse("12")} {Parse("x")}"));
        console.Log(string.Create(CultureInfo.InvariantCulture, $"{Halved("12", 2)} {Halved("x", 2)}"));
        console.Log(Checked(7).ToString(CultureInfo.InvariantCulture));
        console.Log(string.Create(CultureInfo.InvariantCulture, $"{OrZero(null)} {OrZero(5)}"));
        Varying();
        Node list = new Node(1, new Node(2, new Node(3, null)));
        console.Log(list.Last().ToString(CultureInfo.InvariantCulture));
        Node? tail = list.Next;
        if (tail != null)
        {
            console.Log(tail.Value.ToString(CultureInfo.InvariantCulture));
        }
        KeyValuePair<string, int>? pair = PairIf(true);
        if (pair != null)
        {
            console.Log(pair.Value.Key + " " + pair.Value.Value.ToString(CultureInfo.InvariantCulture));
        }
        try
        {
            Positive(-1);
        }
        catch (Negative)
        {
            console.Log("negative");
        }
        int fallback;
        try
        {
            fallback = Positive(-2);
        }
        catch (Negative)
        {
            fallback = 0;
        }
        console.Log(fallback.ToString(CultureInfo.InvariantCulture));
        console.Log(Reason(1, null) + " " + Reason(-1, null) + " " + Reason(-1, "bad"));
        Reader reader = new Reader(0);
        string value1 = reader.Position.ToString(CultureInfo.InvariantCulture) + " ";
        int t1;
        try
        {
            t1 = reader.Read(-1);
        }
        catch (Negative)
        {
            t1 = -1;
        }
        string @string = string.Create(CultureInfo.InvariantCulture, $"{value1}{t1} {reader.Position} ");
        int t2;
        try
        {
            t2 = reader.Read(4);
        }
        catch (Negative)
        {
            t2 = -1;
        }
        console.Log(string.Create(CultureInfo.InvariantCulture, $"{@string}{t2} {reader.Position}"));
        EvenHalf(3);
        EvenHalf(4);
        console.Log("both " + Both(5).ToString(CultureInfo.InvariantCulture));
    }
}
