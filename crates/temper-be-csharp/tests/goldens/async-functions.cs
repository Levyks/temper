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
        IEnumerable<Tuple<object?>> fn()
        {
            int caseIndex = 0;
            int value = 0;
            int first = 0;
            BrokenPromise? e = null;
            Task<int>? awaited = null;
            Task<int>? awaited2 = null;
            IGeneratorResult<Tuple<object?>> convertedCoroutine(IEnumerable<Tuple<object?>> generator)
            {
                while (true)
                {
                    int caseIndexLocal = caseIndex;
                    caseIndex = -1;
                    switch (caseIndexLocal)
                    {
                        case 0:
                            awaited = port.Ask(n);
                            caseIndex = 2;
                            global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 1:
                            global::TemperLang.Core.Async.BreakWith(done, e!);
                            caseIndex = -1;
                            break;
                        case 2:
                            try
                            {
                                first = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                                awaited2 = port.Ask(first);
                            }
                            catch (BrokenPromise failure)
                            {
                                e = failure;
                                caseIndex = 1;
                                continue;
                            }
                            caseIndex = 3;
                            global::TemperLang.Core.Async.AwakeUpon(awaited2!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 3:
                            try
                            {
                                value = global::TemperLang.Core.Async.GetPromiseResult(awaited2!);
                                global::TemperLang.Core.Async.CompletePromise(done, value);
                            }
                            catch (BrokenPromise failure)
                            {
                                e = failure;
                                caseIndex = 1;
                                continue;
                            }
                            caseIndex = -1;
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

    internal static Task<string> Describe(IPort port, int n)
    {
        TaskCompletionSource<string> done = new TaskCompletionSource<string>();
        IEnumerable<Tuple<object?>> fn()
        {
            int caseIndex = 0;
            int r = 0;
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
                            if (n == 0)
                            {
                                global::TemperLang.Core.Async.CompletePromise(done, "zero");
                                return Core.Done<Tuple<object?>>();
                            }
                            caseIndex = 3;
                            break;
                        case 1:
                            r = -1;
                            caseIndex = 2;
                            break;
                        case 2:
                            if (r < 0)
                            {
                                global::TemperLang.Core.Async.CompletePromise(done, "failed");
                                return Core.Done<Tuple<object?>>();
                            }
                            else
                            {
                                global::TemperLang.Core.Async.CompletePromise(done, "got " + r.ToString(CultureInfo.InvariantCulture));
                                return Core.Done<Tuple<object?>>();
                            }
                        case 3:
                            awaited = port.Ask(n);
                            caseIndex = 4;
                            global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 4:
                            try
                            {
                                r = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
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
        global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
        return done.Task;
    }

    internal static Task<int> Read(ISource source, IPort port)
    {
        TaskCompletionSource<int> done = new TaskCompletionSource<int>();
        IEnumerable<Tuple<object?>> fn()
        {
            int caseIndex = 0;
            int value = 0;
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
                            if (source is Asked)
                            {
                                caseIndex = 2;
                            }
                            else
                            {
                                caseIndex = 4;
                            }
                            break;
                        case 1:
                            global::TemperLang.Core.Async.BreakWith(done, e!);
                            caseIndex = -1;
                            break;
                        case 2:
                            awaited = port.Ask(((Asked)source).N);
                            caseIndex = 5;
                            global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 3:
                            global::TemperLang.Core.Async.CompletePromise(done, value);
                            caseIndex = -1;
                            break;
                        case 4:
                            {
                                int int32;
                                if (source is Fixed)
                                {
                                    int32 = ((Fixed)source).N;
                                }
                                else
                                {
                                    throw Core.Panic("panic");
                                }
                                value = int32;
                                caseIndex = 3;
                                break;
                            }
                        case 5:
                            try
                            {
                                t = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                                global::TemperLang.Core.Async.CompletePromise(done, t);
                            }
                            catch (BrokenPromise failure)
                            {
                                e = failure;
                                caseIndex = 1;
                                continue;
                            }
                            return Core.Done<Tuple<object?>>();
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

    internal static Task<int> Total(IPort port)
    {
        TaskCompletionSource<int> done = new TaskCompletionSource<int>();
        IEnumerable<Tuple<object?>> fn()
        {
            int caseIndex = 0;
            int value = 0;
            int sum = 0;
            int i = 0;
            int one = 0;
            BrokenPromise? e = null;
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
                            sum = 0;
                            i = 0;
                            caseIndex = 2;
                            break;
                        case 1:
                            global::TemperLang.Core.Async.BreakWith(done, e!);
                            caseIndex = -1;
                            break;
                        case 2:
                            if (i < 4)
                            {
                                caseIndex = 3;
                            }
                            else
                            {
                                caseIndex = 4;
                            }
                            break;
                        case 3:
                            if (i == 2)
                            {
                                caseIndex = 5;
                            }
                            else
                            {
                                caseIndex = 6;
                            }
                            break;
                        case 4:
                            value = sum;
                            global::TemperLang.Core.Async.CompletePromise(done, value);
                            caseIndex = -1;
                            break;
                        case 5:
                            i = i + 1;
                            caseIndex = 2;
                            break;
                        case 6:
                            awaited = port.Ask(i);
                            caseIndex = 7;
                            global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 7:
                            try
                            {
                                one = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                                sum = sum + one;
                                i = i + 1;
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

    internal static Task<T> Later<T>(T x)
    {
        TaskCompletionSource<T> done = new TaskCompletionSource<T>();
        IEnumerable<Tuple<object?>> fn()
        {
            int caseIndex = 0;
            Optional<T> value = Optional<T>.None;
            IGeneratorResult<Tuple<object?>> convertedCoroutine(IEnumerable<Tuple<object?>> generator)
            {
                int caseIndexLocal = caseIndex;
                caseIndex = -1;
                switch (caseIndexLocal)
                {
                    case 0:
                        value = x;
                        global::TemperLang.Core.Async.CompletePromise(done, value!.Value);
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

    internal static Task<int> Deep(IPort port)
    {
        TaskCompletionSource<int> done = new TaskCompletionSource<int>();
        IEnumerable<Tuple<object?>> fn()
        {
            int caseIndex = 0;
            int value = 0;
            BrokenPromise? e = null;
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
                            awaited = AskTwice(port, -7);
                            caseIndex = 2;
                            global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 1:
                            global::TemperLang.Core.Async.BreakWith(done, e!);
                            caseIndex = -1;
                            break;
                        case 2:
                            try
                            {
                                value = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                                global::TemperLang.Core.Async.CompletePromise(done, value);
                            }
                            catch (BrokenPromise failure)
                            {
                                e = failure;
                                caseIndex = 1;
                                continue;
                            }
                            caseIndex = -1;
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

    /// <exception cref="Negative">Where it fails with Negative.</exception>
    internal static int Half(int n)
    {
        if (n < 0)
        {
            throw new Negative(n);
        }
        return Core.DivSafe(n, 2);
    }

    internal static Task<int> Halved(int n)
    {
        TaskCompletionSource<int> done = new TaskCompletionSource<int>();
        IEnumerable<Tuple<object?>> fn()
        {
            int caseIndex = 0;
            int value = 0;
            IGeneratorResult<Tuple<object?>> convertedCoroutine(IEnumerable<Tuple<object?>> generator)
            {
                int caseIndexLocal = caseIndex;
                caseIndex = -1;
                switch (caseIndexLocal)
                {
                    case 0:
                        try
                        {
                            value = Half(n);
                            global::TemperLang.Core.Async.CompletePromise(done, value);
                        }
                        catch (Negative e)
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

    internal static Task<int> Broken()
    {
        TaskCompletionSource<int> done = new TaskCompletionSource<int>();
        global::TemperLang.Core.Async.BreakPromise(done);
        return done.Task;
    }

    internal static Task<int> Through()
    {
        TaskCompletionSource<int> done = new TaskCompletionSource<int>();
        IEnumerable<Tuple<object?>> fn()
        {
            int caseIndex = 0;
            int value = 0;
            BrokenPromise? e = null;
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
                            awaited = Broken();
                            caseIndex = 2;
                            global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 1:
                            global::TemperLang.Core.Async.BreakWith(done, e!);
                            caseIndex = -1;
                            break;
                        case 2:
                            try
                            {
                                value = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                                global::TemperLang.Core.Async.CompletePromise(done, value);
                            }
                            catch (BrokenPromise failure)
                            {
                                e = failure;
                                caseIndex = 1;
                                continue;
                            }
                            caseIndex = -1;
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

    internal static string Why(BrokenPromise e)
    {
        Exception? cause = e.InnerException;
        if (cause != null && cause is Negative)
        {
            return "negative " + ((Negative)cause).N.ToString(CultureInfo.InvariantCulture);
        }
        else
        {
            string? subject = cause == null ? null : cause.Message;
            if (subject == null)
            {
                return "none";
            }
            else
            {
                return subject;
            }
        }
    }

    internal static Task<string> Explain(Task<int> p)
    {
        TaskCompletionSource<string> done = new TaskCompletionSource<string>();
        IEnumerable<Tuple<object?>> fn()
        {
            int caseIndex = 0;
            string value = "";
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
                            value = Why(e!);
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

    internal static Task<IReadOnlyList<int>> Search(IPort port, int n)
    {
        TaskCompletionSource<IReadOnlyList<int>> done = new TaskCompletionSource<IReadOnlyList<int>>();
        IEnumerable<Tuple<object?>> fn()
        {
            int caseIndex = 0;
            int i = 0;
            int got = 0;
            Exception? e = null;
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
                            i = 1;
                            caseIndex = 2;
                            break;
                        case 1:
                            global::TemperLang.Core.Async.BreakWith(done, e!);
                            caseIndex = -1;
                            break;
                        case 2:
                            if (i < 3)
                            {
                                caseIndex = 3;
                            }
                            else
                            {
                                caseIndex = 4;
                            }
                            break;
                        case 3:
                            awaited = port.Ask(i);
                            caseIndex = 5;
                            global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 4:
                            try
                            {
                                throw new Negative(-n);
                            }
                            catch (Negative failure)
                            {
                                e = failure;
                                caseIndex = 1;
                                continue;
                            }
                        case 5:
                            try
                            {
                                got = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                                if (got == n)
                                {
                                    caseIndex = 6;
                                }
                                else
                                {
                                    caseIndex = 7;
                                }
                            }
                            catch (BrokenPromise failure)
                            {
                                e = failure;
                                caseIndex = 1;
                                continue;
                            }
                            break;
                        case 6:
                            global::TemperLang.Core.Async.CompletePromise(done, Listed.CreateReadOnlyList<int>(i));
                            return Core.Done<Tuple<object?>>();
                        case 7:
                            i = i + 1;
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

    /// <exception cref="Negative">Where it fails with Negative.</exception>
    internal static IReadOnlyList<int> Sure(int n)
    {
        if (n > 0)
        {
            return Listed.CreateReadOnlyList<int>(n);
        }
        throw new Negative(n);
    }

    internal static Task<int> Found(IPort port, int n)
    {
        TaskCompletionSource<int> done = new TaskCompletionSource<int>();
        IEnumerable<Tuple<object?>> fn()
        {
            int caseIndex = 0;
            int value = 0;
            Exception? cause = null;
            BrokenPromise? e = null;
            IReadOnlyList<int>? t = null;
            Task<IReadOnlyList<int>>? awaited = null;
            IGeneratorResult<Tuple<object?>> convertedCoroutine(IEnumerable<Tuple<object?>> generator)
            {
                while (true)
                {
                    int caseIndexLocal = caseIndex;
                    caseIndex = -1;
                    switch (caseIndexLocal)
                    {
                        case 0:
                            awaited = Search(port, n);
                            caseIndex = 3;
                            global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 1:
                            cause = e!.InnerException;
                            value = cause != null && cause! is Negative ? ((Negative)cause!).N : 0;
                            caseIndex = 2;
                            break;
                        case 2:
                            global::TemperLang.Core.Async.CompletePromise(done, value);
                            return Core.Done<Tuple<object?>>();
                        case 3:
                            try
                            {
                                t = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                                value = t!.Count;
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

    static AsyncFunctionsGlobal()
    {
        console = Support.Logging.LoggingConsoleFactory.CreateConsole("AsyncFunctions");
        doubler = new Doubler();
        IEnumerable<Tuple<object?>> fn()
        {
            int caseIndex = 0;
            int t = 0;
            Task<int>? awaited = null;
            int t2 = 0;
            Task<int>? awaited2 = null;
            string t3 = "";
            Task<string>? awaited3 = null;
            string t4 = "";
            Task<string>? awaited4 = null;
            string t5 = "";
            Task<string>? awaited5 = null;
            int t6 = 0;
            Task<int>? awaited6 = null;
            int t7 = 0;
            Task<int>? awaited7 = null;
            int t8 = 0;
            Task<int>? awaited8 = null;
            string t9 = "";
            Task<string>? awaited9 = null;
            string t10 = "";
            Task<string>? awaited10 = null;
            string t11 = "";
            Task<string>? awaited11 = null;
            string t12 = "";
            Task<string>? awaited12 = null;
            string t13 = "";
            Task<string>? awaited13 = null;
            string t14 = "";
            Task<string>? awaited14 = null;
            int t15 = 0;
            Task<int>? awaited15 = null;
            int t16 = 0;
            Task<int>? awaited16 = null;
            IGeneratorResult<Tuple<object?>> convertedCoroutine(IEnumerable<Tuple<object?>> generator)
            {
                while (true)
                {
                    int caseIndexLocal = caseIndex;
                    caseIndex = -1;
                    switch (caseIndexLocal)
                    {
                        case 0:
                            awaited = AskTwice(doubler, 3);
                            caseIndex = 3;
                            global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 1:
                            t = -1;
                            caseIndex = 2;
                            break;
                        case 2:
                            console.Log("twice " + t.ToString(CultureInfo.InvariantCulture));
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
                            console.Log("fails " + t2.ToString(CultureInfo.InvariantCulture));
                            caseIndex = 10;
                            break;
                        case 6:
                            awaited2 = AskTwice(doubler, -3);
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
                            t3 = "?";
                            caseIndex = 9;
                            break;
                        case 9:
                            console.Log(t3);
                            caseIndex = 14;
                            break;
                        case 10:
                            awaited3 = Describe(doubler, 0);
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
                            awaited4 = Describe(doubler, 1);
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
                            caseIndex = 22;
                            break;
                        case 18:
                            awaited5 = Describe(doubler, -1);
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
                        case 20:
                            t6 = -1;
                            caseIndex = 21;
                            break;
                        case 21:
                            console.Log("asked " + t6.ToString(CultureInfo.InvariantCulture));
                            caseIndex = 26;
                            break;
                        case 22:
                            awaited6 = Read(new Asked(5), doubler);
                            caseIndex = 23;
                            global::TemperLang.Core.Async.AwakeUpon(awaited6!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 23:
                            try
                            {
                                t6 = global::TemperLang.Core.Async.GetPromiseResult(awaited6!);
                            }
                            catch (BrokenPromise)
                            {
                                caseIndex = 20;
                                continue;
                            }
                            caseIndex = 21;
                            break;
                        case 24:
                            t7 = -1;
                            caseIndex = 25;
                            break;
                        case 25:
                            console.Log("fixed " + t7.ToString(CultureInfo.InvariantCulture));
                            caseIndex = 30;
                            break;
                        case 26:
                            awaited7 = Read(new Fixed(5), doubler);
                            caseIndex = 27;
                            global::TemperLang.Core.Async.AwakeUpon(awaited7!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 27:
                            try
                            {
                                t7 = global::TemperLang.Core.Async.GetPromiseResult(awaited7!);
                            }
                            catch (BrokenPromise)
                            {
                                caseIndex = 24;
                                continue;
                            }
                            caseIndex = 25;
                            break;
                        case 28:
                            t8 = -1;
                            caseIndex = 29;
                            break;
                        case 29:
                            console.Log("total " + t8.ToString(CultureInfo.InvariantCulture));
                            caseIndex = 34;
                            break;
                        case 30:
                            awaited8 = Total(doubler);
                            caseIndex = 31;
                            global::TemperLang.Core.Async.AwakeUpon(awaited8!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 31:
                            try
                            {
                                t8 = global::TemperLang.Core.Async.GetPromiseResult(awaited8!);
                            }
                            catch (BrokenPromise)
                            {
                                caseIndex = 28;
                                continue;
                            }
                            caseIndex = 29;
                            break;
                        case 32:
                            t9 = "?";
                            caseIndex = 33;
                            break;
                        case 33:
                            console.Log(t9);
                            console.Log("calls " + doubler.Calls.ToString(CultureInfo.InvariantCulture));
                            caseIndex = 38;
                            break;
                        case 34:
                            awaited9 = Later("later");
                            caseIndex = 35;
                            global::TemperLang.Core.Async.AwakeUpon(awaited9!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 35:
                            try
                            {
                                t9 = global::TemperLang.Core.Async.GetPromiseResult(awaited9!);
                            }
                            catch (BrokenPromise)
                            {
                                caseIndex = 32;
                                continue;
                            }
                            caseIndex = 33;
                            break;
                        case 36:
                            t10 = "?";
                            caseIndex = 37;
                            break;
                        case 37:
                            console.Log(t10);
                            caseIndex = 42;
                            break;
                        case 38:
                            awaited10 = Explain(doubler.Ask(4));
                            caseIndex = 39;
                            global::TemperLang.Core.Async.AwakeUpon(awaited10!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 39:
                            try
                            {
                                t10 = global::TemperLang.Core.Async.GetPromiseResult(awaited10!);
                            }
                            catch (BrokenPromise)
                            {
                                caseIndex = 36;
                                continue;
                            }
                            caseIndex = 37;
                            break;
                        case 40:
                            t11 = "?";
                            caseIndex = 41;
                            break;
                        case 41:
                            console.Log(t11);
                            caseIndex = 46;
                            break;
                        case 42:
                            awaited11 = Explain(Deep(doubler));
                            caseIndex = 43;
                            global::TemperLang.Core.Async.AwakeUpon(awaited11!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 43:
                            try
                            {
                                t11 = global::TemperLang.Core.Async.GetPromiseResult(awaited11!);
                            }
                            catch (BrokenPromise)
                            {
                                caseIndex = 40;
                                continue;
                            }
                            caseIndex = 41;
                            break;
                        case 44:
                            t12 = "?";
                            caseIndex = 45;
                            break;
                        case 45:
                            console.Log(t12);
                            caseIndex = 50;
                            break;
                        case 46:
                            awaited12 = Explain(Halved(-5));
                            caseIndex = 47;
                            global::TemperLang.Core.Async.AwakeUpon(awaited12!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 47:
                            try
                            {
                                t12 = global::TemperLang.Core.Async.GetPromiseResult(awaited12!);
                            }
                            catch (BrokenPromise)
                            {
                                caseIndex = 44;
                                continue;
                            }
                            caseIndex = 45;
                            break;
                        case 48:
                            t13 = "?";
                            caseIndex = 49;
                            break;
                        case 49:
                            console.Log(t13);
                            caseIndex = 54;
                            break;
                        case 50:
                            awaited13 = Explain(Broken());
                            caseIndex = 51;
                            global::TemperLang.Core.Async.AwakeUpon(awaited13!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 51:
                            try
                            {
                                t13 = global::TemperLang.Core.Async.GetPromiseResult(awaited13!);
                            }
                            catch (BrokenPromise)
                            {
                                caseIndex = 48;
                                continue;
                            }
                            caseIndex = 49;
                            break;
                        case 52:
                            t14 = "?";
                            caseIndex = 53;
                            break;
                        case 53:
                            console.Log(t14);
                            caseIndex = 58;
                            break;
                        case 54:
                            awaited14 = Explain(Through());
                            caseIndex = 55;
                            global::TemperLang.Core.Async.AwakeUpon(awaited14!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 55:
                            try
                            {
                                t14 = global::TemperLang.Core.Async.GetPromiseResult(awaited14!);
                            }
                            catch (BrokenPromise)
                            {
                                caseIndex = 52;
                                continue;
                            }
                            caseIndex = 53;
                            break;
                        case 56:
                            t15 = 0;
                            caseIndex = 57;
                            break;
                        case 57:
                            console.Log("found " + t15.ToString(CultureInfo.InvariantCulture));
                            caseIndex = 62;
                            break;
                        case 58:
                            awaited15 = Found(doubler, 4);
                            caseIndex = 59;
                            global::TemperLang.Core.Async.AwakeUpon(awaited15!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 59:
                            try
                            {
                                t15 = global::TemperLang.Core.Async.GetPromiseResult(awaited15!);
                            }
                            catch (BrokenPromise)
                            {
                                caseIndex = 56;
                                continue;
                            }
                            caseIndex = 57;
                            break;
                        case 60:
                            t16 = 0;
                            caseIndex = 61;
                            break;
                        case 61:
                            {
                                console.Log("found " + t16.ToString(CultureInfo.InvariantCulture));
                                IReadOnlyList<int> t1;
                                try
                                {
                                    t1 = Sure(2);
                                }
                                catch (Negative)
                                {
                                    t1 = Listed.CreateReadOnlyList<int>();
                                }
                                string @string = "sure " + t1.Count.ToString(CultureInfo.InvariantCulture) + " ";
                                IReadOnlyList<int> t17;
                                try
                                {
                                    t17 = Sure(-2);
                                }
                                catch (Negative)
                                {
                                    t17 = Listed.CreateReadOnlyList<int>();
                                }
                                console.Log(@string + t17.Count.ToString(CultureInfo.InvariantCulture));
                                return Core.Done<Tuple<object?>>();
                            }
                        case 62:
                            awaited16 = Found(doubler, 5);
                            caseIndex = 63;
                            global::TemperLang.Core.Async.AwakeUpon(awaited16!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 63:
                            try
                            {
                                t16 = global::TemperLang.Core.Async.GetPromiseResult(awaited16!);
                            }
                            catch (BrokenPromise)
                            {
                                caseIndex = 60;
                                continue;
                            }
                            caseIndex = 61;
                            break;
                        default:
                            return Core.Done<Tuple<object?>>();
                    }
                }
            }
            return Core.AdaptGeneratorFn<Tuple<object?>>((Func<IEnumerable<Tuple<object?>>, IGeneratorResult<Tuple<object?>>>)convertedCoroutine);
        }
        global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
    }
}
