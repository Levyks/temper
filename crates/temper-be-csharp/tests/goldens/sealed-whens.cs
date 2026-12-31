using System;
using System.Globalization;
using TemperLang.Core;

namespace SealedWhens;

public static class SealedWhensGlobal
{
    internal static IShape ShapeOf(int n)
    {
        if (n > 1)
        {
            return new Line(n);
        }
        else
        {
            return new Dot(n);
        }
    }

    internal static string Named(IShape s)
    {
        string name;
        string @string;
        if (s is Dot)
        {
            @string = "dot";
        }
        else
        {
            string value;
            if (s is Line)
            {
                value = "line";
            }
            else
            {
                Environment.FailFast("panic");
                throw new InvalidOperationException();
            }
            @string = value;
        }
        name = @string;
        return name;
    }

    internal static string Pair(IShape s, IShape t)
    {
        if (s is Dot)
        {
            if (t is Dot)
            {
                return "dd";
            }
            else if (t is Line)
            {
                return "dl";
            }
            else
            {
                Environment.FailFast("panic");
                throw new InvalidOperationException();
            }
        }
        else if (s is Line)
        {
            return "l";
        }
        else
        {
            Environment.FailFast("panic");
            throw new InvalidOperationException();
        }
    }

    internal static int Doubled(int n)
    {
        return n * 2;
    }

    internal static int Code(IShape s, bool early)
    {
        if (early)
        {
            int int32;
            if (s is Dot)
            {
                int32 = 1;
            }
            else
            {
                int value;
                if (s is Line)
                {
                    value = 2;
                }
                else
                {
                    Environment.FailFast("panic");
                    throw new InvalidOperationException();
                }
                int32 = value;
            }
            return int32;
        }
        if (s.Size > 1)
        {
            if (s is Dot)
            {
                return 10;
            }
            else if (s is Line)
            {
                return 20;
            }
            else
            {
                Environment.FailFast("panic");
                throw new InvalidOperationException();
            }
        }
        else
        {
            int int321;
            if (s is Dot)
            {
                int321 = 3;
            }
            else
            {
                int value;
                if (s is Line)
                {
                    value = 4;
                }
                else
                {
                    Environment.FailFast("panic");
                    throw new InvalidOperationException();
                }
                int321 = value;
            }
            return Doubled(int321);
        }
    }

    internal static string Kind(IBody? b)
    {
        if (b == null)
        {
            return "none";
        }
        else if (b is Sheet || b is Wire)
        {
            return "thin";
        }
        else if (b is Cube)
        {
            return "cube";
        }
        else if (b is Ball)
        {
            return "ball";
        }
        else
        {
            Environment.FailFast("panic");
            throw new InvalidOperationException();
        }
    }

    internal static string Told(IOutcome<int> o)
    {
        if (o is Done<int>)
        {
            return "done " + ((Done<int>)o).Value.ToString(CultureInfo.InvariantCulture);
        }
        else if (o is Failed<int>)
        {
            return ((Failed<int>)o).Why;
        }
        else
        {
            Environment.FailFast("panic");
            throw new InvalidOperationException();
        }
    }

    static SealedWhensGlobal()
    {
        ILoggingConsole console = Support.Logging.LoggingConsoleFactory.CreateConsole("SealedWhens");
        IShape dot = ShapeOf(1);
        IShape line = ShapeOf(2);
        console.Log(Named(dot) + " " + Named(line) + " " + Pair(dot, line) + " " + Pair(line, dot));
        console.Log(string.Create(CultureInfo.InvariantCulture, $"{Code(line, true)} {Code(dot, false)} {Code(line, false)} {new Namer().Name(line)}"));
        console.Log(Kind(null) + " " + Kind(new Wire()) + " " + Kind(new Cube()) + " " + Kind(new Ball()));
        console.Log(Told(new Done<int>(7)) + ", " + Told(new Failed<int>("failed")));
    }
}
