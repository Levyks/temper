using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using TemperLang.Core;

namespace AsyncFunctions;

public class Gauge
{
    private int level;

    public Gauge(int level)
    {
        this.level = level;
    }

    public int Level
    {
        get
        {
            return this.level;
        }
        set
        {
            this.level = value;
        }
    }

    public Task<int> Fill(IPort port, int n)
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
                                t = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                                this.level = t;
                                value = this.level;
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
}
