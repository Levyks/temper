using System;
using System.Collections.Generic;
using System.Globalization;
using System.Threading.Tasks;
using TemperLang.Core;
using TemperLang.Std.Cancellation;

namespace Cancellation;

public static class CancellationGlobal
{
    internal static readonly ILoggingConsole console;
    internal static readonly CancelSource source;
    internal static readonly ICancelToken token;
    internal static readonly TaskCompletionSource<int> quick;
    internal static readonly TaskCompletionSource<int> slow;
    internal static readonly TaskCompletionSource<int> stuck;
    internal static readonly CancelSource other;

    internal static string Checked(ICancelToken token)
    {
        try
        {
            token.Check();
            return "goes on";
        }
        catch
        {
            return "stops";
        }
    }

    static CancellationGlobal()
    {
        console = Support.Logging.LoggingConsoleFactory.CreateConsole("Cancellation");
        source = new CancelSource();
        token = source.Token;
        console.Log("cancelled " + (token.IsCancelled ? "true" : "false"));
        token.OnCancel(() => console.Log("one"));
        ICancelRegistration gone = token.OnCancel(() => console.Log("not shown"));
        void fn3()
        {
            console.Log("three " + (token.IsCancelled ? "true" : "false"));
            token.OnCancel(() => console.Log("nested, at once"));
        }
        token.OnCancel(fn3);
        gone.Remove();
        gone.Remove();
        console.Log(Checked(token));
        quick = new TaskCompletionSource<int>();
        slow = new TaskCompletionSource<int>();
        stuck = new TaskCompletionSource<int>();
        other = new CancelSource();
        IEnumerable<Tuple<object?>> fn4Steps1()
        {
            int t1;
            {
                Task<int> promise1;
                try
                {
                    promise1 = global::TemperLang.Std.Cancellation.CancellationGlobal.Cancellable(quick.Task, other.Token);
                }
                catch
                {
                    goto CATCH1;
                }
                yield return global::TemperLang.Core.Async.AwakeUpon(promise1);
                try
                {
                    t1 = promise1.Result;
                }
                catch
                {
                    goto CATCH1;
                }
                goto OK1;
                CATCH1: ;
                {
                    t1 = -1;
                }
                OK1: ;
            }
            console.Log("quick " + t1.ToString(CultureInfo.InvariantCulture));
            int t2;
            {
                Task<int> promise2;
                try
                {
                    promise2 = global::TemperLang.Std.Cancellation.CancellationGlobal.Cancellable(stuck.Task, token);
                }
                catch
                {
                    goto CATCH2;
                }
                yield return global::TemperLang.Core.Async.AwakeUpon(promise2);
                try
                {
                    t2 = promise2.Result;
                }
                catch
                {
                    goto CATCH2;
                }
                goto OK2;
                CATCH2: ;
                {
                    t2 = -1;
                }
                OK2: ;
            }
            console.Log("stuck " + t2.ToString(CultureInfo.InvariantCulture));
            int t3;
            {
                Task<int> promise3;
                try
                {
                    promise3 = global::TemperLang.Std.Cancellation.CancellationGlobal.Cancellable(slow.Task, token);
                }
                catch
                {
                    goto CATCH3;
                }
                yield return global::TemperLang.Core.Async.AwakeUpon(promise3);
                try
                {
                    t3 = promise3.Result;
                }
                catch
                {
                    goto CATCH3;
                }
                goto OK3;
                CATCH3: ;
                {
                    t3 = -1;
                }
                OK3: ;
            }
            console.Log("slow " + t3.ToString(CultureInfo.InvariantCulture));
        }
        IGenerator<Tuple<object?>> fn4()
        {
            return Core.AdaptGenerator<Tuple<object?>>(fn4Steps1);
        }
        global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn4);
        IEnumerable<Tuple<object?>> fn5Steps1()
        {
            global::TemperLang.Core.Async.CompletePromise(quick, 1);
            int got;
            {
                Task<int> promise4;
                try
                {
                    promise4 = quick.Task;
                }
                catch
                {
                    goto CATCH4;
                }
                yield return global::TemperLang.Core.Async.AwakeUpon(promise4);
                try
                {
                    got = promise4.Result;
                }
                catch
                {
                    goto CATCH4;
                }
                goto OK4;
                CATCH4: ;
                {
                    got = 0;
                }
                OK4: ;
            }
            console.Log("got " + got.ToString(CultureInfo.InvariantCulture));
            source.Cancel();
            source.Cancel();
            console.Log(Checked(token));
            token.OnCancel(() => console.Log("late, at once"));
            global::TemperLang.Core.Async.CompletePromise(slow, 9);
            global::TemperLang.Core.Async.CompletePromise(stuck, 9);
        }
        IGenerator<Tuple<object?>> fn5()
        {
            return Core.AdaptGenerator<Tuple<object?>>(fn5Steps1);
        }
        global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn5);
    }
}
