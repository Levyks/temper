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
        catch (Cancelled e)
        {
            return "stops: " + e.Message;
        }
    }

    internal static Task<int> Lost()
    {
        TaskCompletionSource<int> done = new TaskCompletionSource<int>();
        IEnumerable<Tuple<object?>> fn()
        {
            int caseIndex = 0;
            IGeneratorResult<Tuple<object?>> convertedCoroutine(IEnumerable<Tuple<object?>> generator)
            {
                int caseIndexLocal = caseIndex;
                caseIndex = -1;
                switch (caseIndexLocal)
                {
                    case 0:
                        try
                        {
                            throw new PortLost(3);
                        }
                        catch (PortLost e)
                        {
                            global::TemperLang.Core.Async.BreakWith(done, e);
                        }
                        return Core.Done<Tuple<object?>>();
                    default:
                        return Core.Done<Tuple<object?>>();
                }
            }
            return Core.AdaptGeneratorFn<Tuple<object?>>((Func<IEnumerable<Tuple<object?>>, IGeneratorResult<Tuple<object?>>>)convertedCoroutine);
        }
        global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
        return done.Task;
    }

    internal static Task<string> Why(Task<int> p)
    {
        TaskCompletionSource<string> done = new TaskCompletionSource<string>();
        IEnumerable<Tuple<object?>> fn()
        {
            int caseIndex = 0;
            string value = "";
            Exception? cause = null;
            BrokenPromise? e = null;
            int t = 0;
            Task<int>? awaited = null;
            IGeneratorResult<Tuple<object?>> convertedCoroutine(IEnumerable<Tuple<object?>> generator)
            {
                while (true)
                {
                    int caseIndexLocal = caseIndex;
                    caseIndex = -1;
                    switch (caseIndexLocal)
                    {
                        case 0:
                            awaited = p;
                            caseIndex = 3;
                            global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 1:
                            cause = e!.InnerException;
                            value = cause != null && cause! is Cancelled ? "was cancelled" : cause != null && cause! is PortLost ? "lost port " + ((PortLost)cause!).Port.ToString(CultureInfo.InvariantCulture) : "no reason";
                            caseIndex = 2;
                            break;
                        case 2:
                            global::TemperLang.Core.Async.CompletePromise(done, value);
                            return Core.Done<Tuple<object?>>();
                        case 3:
                            try
                            {
                                t = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                                value = "gave " + t.ToString(CultureInfo.InvariantCulture);
                            }
                            catch (BrokenPromise failure)
                            {
                                e = failure;
                                caseIndex = 1;
                                continue;
                            }
                            caseIndex = 2;
                            break;
                        default:
                            return Core.Done<Tuple<object?>>();
                    }
                }
            }
            return Core.AdaptGeneratorFn<Tuple<object?>>((Func<IEnumerable<Tuple<object?>>, IGeneratorResult<Tuple<object?>>>)convertedCoroutine);
        }
        global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
        return done.Task;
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
        IEnumerable<Tuple<object?>> fn4()
        {
            int caseIndex = 0;
            int t = 0;
            Task<int>? awaited = null;
            int t2 = 0;
            Task<int>? awaited2 = null;
            int t3 = 0;
            Task<int>? awaited3 = null;
            string t4 = "";
            Task<string>? awaited4 = null;
            string t5 = "";
            Task<string>? awaited5 = null;
            IGeneratorResult<Tuple<object?>> convertedCoroutine(IEnumerable<Tuple<object?>> generator)
            {
                while (true)
                {
                    int caseIndexLocal = caseIndex;
                    caseIndex = -1;
                    switch (caseIndexLocal)
                    {
                        case 0:
                            awaited = global::TemperLang.Std.Cancellation.CancellationGlobal.Cancellable(quick.Task, other.Token);
                            caseIndex = 3;
                            global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 1:
                            t = -1;
                            caseIndex = 2;
                            break;
                        case 2:
                            console.Log("quick " + t.ToString(CultureInfo.InvariantCulture));
                            caseIndex = 6;
                            break;
                        case 3:
                            try
                            {
                                t = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                            }
                            catch (BrokenPromise)
                            {
                                caseIndex = 1;
                                continue;
                            }
                            caseIndex = 2;
                            break;
                        case 4:
                            t2 = -1;
                            caseIndex = 5;
                            break;
                        case 5:
                            console.Log("stuck " + t2.ToString(CultureInfo.InvariantCulture));
                            caseIndex = 10;
                            break;
                        case 6:
                            awaited2 = global::TemperLang.Std.Cancellation.CancellationGlobal.Cancellable(stuck.Task, token);
                            caseIndex = 7;
                            global::TemperLang.Core.Async.AwakeUpon(awaited2!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 7:
                            try
                            {
                                t2 = global::TemperLang.Core.Async.GetPromiseResult(awaited2!);
                            }
                            catch (BrokenPromise)
                            {
                                caseIndex = 4;
                                continue;
                            }
                            caseIndex = 5;
                            break;
                        case 8:
                            t3 = -1;
                            caseIndex = 9;
                            break;
                        case 9:
                            console.Log("slow " + t3.ToString(CultureInfo.InvariantCulture));
                            caseIndex = 14;
                            break;
                        case 10:
                            awaited3 = global::TemperLang.Std.Cancellation.CancellationGlobal.Cancellable(slow.Task, token);
                            caseIndex = 11;
                            global::TemperLang.Core.Async.AwakeUpon(awaited3!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 11:
                            try
                            {
                                t3 = global::TemperLang.Core.Async.GetPromiseResult(awaited3!);
                            }
                            catch (BrokenPromise)
                            {
                                caseIndex = 8;
                                continue;
                            }
                            caseIndex = 9;
                            break;
                        case 12:
                            t4 = "?";
                            caseIndex = 13;
                            break;
                        case 13:
                            console.Log(t4);
                            caseIndex = 18;
                            break;
                        case 14:
                            awaited4 = Why(global::TemperLang.Std.Cancellation.CancellationGlobal.Cancellable(slow.Task, token));
                            caseIndex = 15;
                            global::TemperLang.Core.Async.AwakeUpon(awaited4!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 15:
                            try
                            {
                                t4 = global::TemperLang.Core.Async.GetPromiseResult(awaited4!);
                            }
                            catch (BrokenPromise)
                            {
                                caseIndex = 12;
                                continue;
                            }
                            caseIndex = 13;
                            break;
                        case 16:
                            t5 = "?";
                            caseIndex = 17;
                            break;
                        case 17:
                            console.Log(t5);
                            return Core.Done<Tuple<object?>>();
                        case 18:
                            awaited5 = Why(global::TemperLang.Std.Cancellation.CancellationGlobal.Cancellable(Lost(), other.Token));
                            caseIndex = 19;
                            global::TemperLang.Core.Async.AwakeUpon(awaited5!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 19:
                            try
                            {
                                t5 = global::TemperLang.Core.Async.GetPromiseResult(awaited5!);
                            }
                            catch (BrokenPromise)
                            {
                                caseIndex = 16;
                                continue;
                            }
                            caseIndex = 17;
                            break;
                        default:
                            return Core.Done<Tuple<object?>>();
                    }
                }
            }
            return Core.AdaptGeneratorFn<Tuple<object?>>((Func<IEnumerable<Tuple<object?>>, IGeneratorResult<Tuple<object?>>>)convertedCoroutine);
        }
        global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn4);
        IEnumerable<Tuple<object?>> fn5()
        {
            int caseIndex = 0;
            int got = 0;
            Task<int>? awaited = null;
            IGeneratorResult<Tuple<object?>> convertedCoroutine(IEnumerable<Tuple<object?>> generator)
            {
                while (true)
                {
                    int caseIndexLocal = caseIndex;
                    caseIndex = -1;
                    switch (caseIndexLocal)
                    {
                        case 0:
                            global::TemperLang.Core.Async.CompletePromise(quick, 1);
                            caseIndex = 3;
                            break;
                        case 1:
                            got = 0;
                            caseIndex = 2;
                            break;
                        case 2:
                            console.Log("got " + got.ToString(CultureInfo.InvariantCulture));
                            source.Cancel();
                            source.Cancel();
                            console.Log(Checked(token));
                            token.OnCancel(() => console.Log("late, at once"));
                            global::TemperLang.Core.Async.CompletePromise(slow, 9);
                            global::TemperLang.Core.Async.CompletePromise(stuck, 9);
                            return Core.Done<Tuple<object?>>();
                        case 3:
                            awaited = quick.Task;
                            caseIndex = 4;
                            global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 4:
                            try
                            {
                                got = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                            }
                            catch (BrokenPromise)
                            {
                                caseIndex = 1;
                                continue;
                            }
                            caseIndex = 2;
                            break;
                        default:
                            return Core.Done<Tuple<object?>>();
                    }
                }
            }
            return Core.AdaptGeneratorFn<Tuple<object?>>((Func<IEnumerable<Tuple<object?>>, IGeneratorResult<Tuple<object?>>>)convertedCoroutine);
        }
        global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn5);
    }
}
