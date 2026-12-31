using System;
using System.Collections.Generic;
using System.Globalization;
using System.Threading.Tasks;
using TemperLang.Core;

namespace AsyncFunctions;

public static class AsyncFunctionsGlobal
{
    internal static readonly ILoggingConsole console;
    internal static readonly Doubler doubler;

    public static Task<int> AskTwice(IPort port, int n)
    {
        TaskCompletionSource<int> done = new TaskCompletionSource<int>();
        IEnumerable<Tuple<object?>> fnSteps1()
        {
            {
                int value;
                Task<int> promise1;
                int first;
                Task<int> promise2;
                try
                {
                    promise1 = port.Ask(n);
                }
                catch
                {
                    goto CATCH1;
                }
                yield return global::TemperLang.Core.Async.AwakeUpon(promise1);
                try
                {
                    first = promise1.Result;
                    promise2 = port.Ask(first);
                }
                catch
                {
                    goto CATCH1;
                }
                yield return global::TemperLang.Core.Async.AwakeUpon(promise2);
                try
                {
                    value = promise2.Result;
                    global::TemperLang.Core.Async.CompletePromise(done, value);
                }
                catch
                {
                    goto CATCH1;
                }
                goto OK1;
                CATCH1: ;
                {
                    global::TemperLang.Core.Async.BreakPromise(done);
                }
                OK1: ;
            }
        }
        IGenerator<Tuple<object?>> fn()
        {
            return Core.AdaptGenerator<Tuple<object?>>(fnSteps1);
        }
        global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
        return done.Task;
    }

    internal static Task<string> Describe(IPort port, int n)
    {
        TaskCompletionSource<string> done = new TaskCompletionSource<string>();
        IEnumerable<Tuple<object?>> fnSteps2()
        {
            {
                int r;
                try
                {
                    if (n == 0)
                    {
                        global::TemperLang.Core.Async.CompletePromise(done, "zero");
                        yield break;
                    }
                }
                catch
                {
                    goto CATCH3;
                }
                {
                    Task<int> promise3;
                    try
                    {
                        try
                        {
                            promise3 = port.Ask(n);
                        }
                        catch
                        {
                            goto CATCH2;
                        }
                    }
                    catch
                    {
                        goto CATCH3;
                    }
                    yield return global::TemperLang.Core.Async.AwakeUpon(promise3);
                    try
                    {
                        try
                        {
                            r = promise3.Result;
                        }
                        catch
                        {
                            goto CATCH2;
                        }
                        goto OK2;
                    }
                    catch
                    {
                        goto CATCH3;
                    }
                    CATCH2: ;
                    try
                    {
                        {
                            r = -1;
                        }
                    }
                    catch
                    {
                        goto CATCH3;
                    }
                    OK2: ;
                }
                try
                {
                    if (r < 0)
                    {
                        global::TemperLang.Core.Async.CompletePromise(done, "failed");
                        yield break;
                    }
                    else
                    {
                        global::TemperLang.Core.Async.CompletePromise(done, "got " + r.ToString(CultureInfo.InvariantCulture));
                        yield break;
                    }
                }
                catch
                {
                    goto CATCH3;
                }
                goto OK3;
                CATCH3: ;
                {
                    global::TemperLang.Core.Async.BreakPromise(done);
                }
                OK3: ;
            }
        }
        IGenerator<Tuple<object?>> fn()
        {
            return Core.AdaptGenerator<Tuple<object?>>(fnSteps2);
        }
        global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
        return done.Task;
    }

    internal static Task<int> Read(ISource source, IPort port)
    {
        TaskCompletionSource<int> done = new TaskCompletionSource<int>();
        IEnumerable<Tuple<object?>> fnSteps3()
        {
            {
                int value;
                try
                {
                    if (!(source is Asked))
                    {
                        goto ELSE1;
                    }
                }
                catch
                {
                    goto CATCH4;
                }
                {
                    Task<int> promise4;
                    try
                    {
                        promise4 = port.Ask(((Asked)source).N);
                    }
                    catch
                    {
                        goto CATCH4;
                    }
                    yield return global::TemperLang.Core.Async.AwakeUpon(promise4);
                    try
                    {
                        global::TemperLang.Core.Async.CompletePromise(done, promise4.Result);
                        yield break;
                    }
                    catch
                    {
                        goto CATCH4;
                    }
                }
                goto END1;
                ELSE1: ;
                {
                    int int32;
                    try
                    {
                        if (source is Fixed)
                        {
                            int32 = ((Fixed)source).N;
                        }
                        else
                        {
                            Environment.FailFast("panic");
                            throw new InvalidOperationException();
                        }
                        value = int32;
                    }
                    catch
                    {
                        goto CATCH4;
                    }
                }
                END1: ;
                try
                {
                    global::TemperLang.Core.Async.CompletePromise(done, value);
                }
                catch
                {
                    goto CATCH4;
                }
                goto OK4;
                CATCH4: ;
                {
                    global::TemperLang.Core.Async.BreakPromise(done);
                }
                OK4: ;
            }
        }
        IGenerator<Tuple<object?>> fn()
        {
            return Core.AdaptGenerator<Tuple<object?>>(fnSteps3);
        }
        global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
        return done.Task;
    }

    internal static Task<int> Total(IPort port)
    {
        TaskCompletionSource<int> done = new TaskCompletionSource<int>();
        IEnumerable<Tuple<object?>> fnSteps4()
        {
            {
                int value;
                int sum;
                int i;
                try
                {
                    sum = 0;
                    i = 0;
                }
                catch
                {
                    goto CATCH5;
                }
                while (true)
                {
                    Task<int> promise5;
                    int one;
                    try
                    {
                        if (!(i < 4))
                        {
                            break;
                        }
                        if (i == 2)
                        {
                            i = i + 1;
                            continue;
                        }
                        promise5 = port.Ask(i);
                    }
                    catch
                    {
                        goto CATCH5;
                    }
                    yield return global::TemperLang.Core.Async.AwakeUpon(promise5);
                    try
                    {
                        one = promise5.Result;
                        sum = sum + one;
                        i = i + 1;
                    }
                    catch
                    {
                        goto CATCH5;
                    }
                }
                try
                {
                    value = sum;
                    global::TemperLang.Core.Async.CompletePromise(done, value);
                }
                catch
                {
                    goto CATCH5;
                }
                goto OK5;
                CATCH5: ;
                {
                    global::TemperLang.Core.Async.BreakPromise(done);
                }
                OK5: ;
            }
        }
        IGenerator<Tuple<object?>> fn()
        {
            return Core.AdaptGenerator<Tuple<object?>>(fnSteps4);
        }
        global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
        return done.Task;
    }

    internal static Task<T> Later<T>(T x)
    {
        TaskCompletionSource<T> done = new TaskCompletionSource<T>();
        IEnumerable<Tuple<object?>> fnSteps5()
        {
            T value = x;
            global::TemperLang.Core.Async.CompletePromise(done, value);
            yield break;
        }
        IGenerator<Tuple<object?>> fn()
        {
            return Core.AdaptGenerator<Tuple<object?>>(fnSteps5);
        }
        global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
        return done.Task;
    }

    static AsyncFunctionsGlobal()
    {
        console = Support.Logging.LoggingConsoleFactory.CreateConsole("AsyncFunctions");
        doubler = new Doubler();
        IEnumerable<Tuple<object?>> fnSteps7()
        {
            int t1;
            {
                Task<int> promise6;
                try
                {
                    promise6 = AskTwice(doubler, 3);
                }
                catch
                {
                    goto CATCH6;
                }
                yield return global::TemperLang.Core.Async.AwakeUpon(promise6);
                try
                {
                    t1 = promise6.Result;
                }
                catch
                {
                    goto CATCH6;
                }
                goto OK6;
                CATCH6: ;
                {
                    t1 = -1;
                }
                OK6: ;
            }
            console.Log("twice " + t1.ToString(CultureInfo.InvariantCulture));
            int t2;
            {
                Task<int> promise7;
                try
                {
                    promise7 = AskTwice(doubler, -3);
                }
                catch
                {
                    goto CATCH7;
                }
                yield return global::TemperLang.Core.Async.AwakeUpon(promise7);
                try
                {
                    t2 = promise7.Result;
                }
                catch
                {
                    goto CATCH7;
                }
                goto OK7;
                CATCH7: ;
                {
                    t2 = -1;
                }
                OK7: ;
            }
            console.Log("fails " + t2.ToString(CultureInfo.InvariantCulture));
            string t3;
            {
                Task<string> promise8;
                try
                {
                    promise8 = Describe(doubler, 0);
                }
                catch
                {
                    goto CATCH8;
                }
                yield return global::TemperLang.Core.Async.AwakeUpon(promise8);
                try
                {
                    t3 = promise8.Result;
                }
                catch
                {
                    goto CATCH8;
                }
                goto OK8;
                CATCH8: ;
                {
                    t3 = "?";
                }
                OK8: ;
            }
            console.Log(t3);
            string t4;
            {
                Task<string> promise9;
                try
                {
                    promise9 = Describe(doubler, 1);
                }
                catch
                {
                    goto CATCH9;
                }
                yield return global::TemperLang.Core.Async.AwakeUpon(promise9);
                try
                {
                    t4 = promise9.Result;
                }
                catch
                {
                    goto CATCH9;
                }
                goto OK9;
                CATCH9: ;
                {
                    t4 = "?";
                }
                OK9: ;
            }
            console.Log(t4);
            string t5;
            {
                Task<string> promise10;
                try
                {
                    promise10 = Describe(doubler, -1);
                }
                catch
                {
                    goto CATCH10;
                }
                yield return global::TemperLang.Core.Async.AwakeUpon(promise10);
                try
                {
                    t5 = promise10.Result;
                }
                catch
                {
                    goto CATCH10;
                }
                goto OK10;
                CATCH10: ;
                {
                    t5 = "?";
                }
                OK10: ;
            }
            console.Log(t5);
            int t6;
            {
                Task<int> promise11;
                try
                {
                    promise11 = Read(new Asked(5), doubler);
                }
                catch
                {
                    goto CATCH11;
                }
                yield return global::TemperLang.Core.Async.AwakeUpon(promise11);
                try
                {
                    t6 = promise11.Result;
                }
                catch
                {
                    goto CATCH11;
                }
                goto OK11;
                CATCH11: ;
                {
                    t6 = -1;
                }
                OK11: ;
            }
            console.Log("asked " + t6.ToString(CultureInfo.InvariantCulture));
            int t7;
            {
                Task<int> promise12;
                try
                {
                    promise12 = Read(new Fixed(5), doubler);
                }
                catch
                {
                    goto CATCH12;
                }
                yield return global::TemperLang.Core.Async.AwakeUpon(promise12);
                try
                {
                    t7 = promise12.Result;
                }
                catch
                {
                    goto CATCH12;
                }
                goto OK12;
                CATCH12: ;
                {
                    t7 = -1;
                }
                OK12: ;
            }
            console.Log("fixed " + t7.ToString(CultureInfo.InvariantCulture));
            int t8;
            {
                Task<int> promise13;
                try
                {
                    promise13 = Total(doubler);
                }
                catch
                {
                    goto CATCH13;
                }
                yield return global::TemperLang.Core.Async.AwakeUpon(promise13);
                try
                {
                    t8 = promise13.Result;
                }
                catch
                {
                    goto CATCH13;
                }
                goto OK13;
                CATCH13: ;
                {
                    t8 = -1;
                }
                OK13: ;
            }
            console.Log("total " + t8.ToString(CultureInfo.InvariantCulture));
            string t9;
            {
                Task<string> promise14;
                try
                {
                    promise14 = Later("later");
                }
                catch
                {
                    goto CATCH14;
                }
                yield return global::TemperLang.Core.Async.AwakeUpon(promise14);
                try
                {
                    t9 = promise14.Result;
                }
                catch
                {
                    goto CATCH14;
                }
                goto OK14;
                CATCH14: ;
                {
                    t9 = "?";
                }
                OK14: ;
            }
            console.Log(t9);
            console.Log("calls " + doubler.Calls.ToString(CultureInfo.InvariantCulture));
        }
        IGenerator<Tuple<object?>> fn()
        {
            return Core.AdaptGenerator<Tuple<object?>>(fnSteps7);
        }
        global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
    }
}
