using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using TemperLang.Core;

namespace AsyncFunctions;

public class Doubler : IPort
{
    private int calls;

    public Doubler()
    {
        this.calls = 0;
    }

    public int Calls
    {
        get
        {
            return this.calls;
        }
        set
        {
            this.calls = value;
        }
    }

    public Task<int> Ask(int n)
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
                            this.calls = this.calls + 1;
                            if (n < 0)
                            {
                                throw new Negative(n);
                            }
                            value = n * 2;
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
}
