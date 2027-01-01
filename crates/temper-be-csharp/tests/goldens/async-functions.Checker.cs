using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using TemperLang.Core;

namespace AsyncFunctions;

public class Checker
{
    private readonly IPort port;
    private int? limit;

    public Checker(IPort port)
    {
        this.port = port;
        this.limit = 50;
    }

    public int? Limit
    {
        get
        {
            return this.limit;
        }
        set
        {
            this.limit = value;
        }
    }

    public bool Within(int n)
    {
        if (n >= 0)
        {
            int? subject1 = this.limit;
            return (subject1 == null ? 0 : subject1.Value) != n;
        }
        else
        {
            return false;
        }
    }

    public Task<int> Check(int n)
    {
        TaskCompletionSource<int> done = new TaskCompletionSource<int>();
        IEnumerable<Tuple<object?>> fn()
        {
            int caseIndex = 0;
            int value = 0;
            int m = 0;
            int got = 0;
            AskException? e2 = null;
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
                            try
                            {
                                m = AsyncFunctionsGlobal.Any(n);
                                if (!this.Within(m))
                                {
                                    throw new Negative(0);
                                }
                            }
                            catch (AskException failure)
                            {
                                e2 = failure;
                                caseIndex = 1;
                                continue;
                            }
                            caseIndex = 4;
                            break;
                        case 1:
                            global::TemperLang.Core.Async.BreakWith(done, e2!);
                            caseIndex = -1;
                            break;
                        case 2:
                            try
                            {
                                throw new Negative(-1, e!);
                            }
                            catch (Negative failure)
                            {
                                e2 = failure;
                                caseIndex = 1;
                                continue;
                            }
                        case 3:
                            value = got;
                            global::TemperLang.Core.Async.CompletePromise(done, value);
                            caseIndex = -1;
                            break;
                        case 4:
                            awaited = this.port.Ask(m);
                            caseIndex = 5;
                            global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                            return new ValueResult<Tuple<object?>>(Core.Empty());
                        case 5:
                            try
                            {
                                got = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                            }
                            catch (BrokenPromise failure)
                            {
                                e = failure;
                                caseIndex = 2;
                                continue;
                            }
                            caseIndex = 3;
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
}
