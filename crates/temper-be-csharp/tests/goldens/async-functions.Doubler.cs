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
        IEnumerable<Tuple<object?>> fnSteps6()
        {
            try
            {
                int value;
                this.calls = this.calls + 1;
                if (n < 0)
                {
                    Core.Bubble();
                }
                value = n * 2;
                global::TemperLang.Core.Async.CompletePromise(done, value);
            }
            catch
            {
                global::TemperLang.Core.Async.BreakPromise(done);
            }
            yield break;
        }
        IGenerator<Tuple<object?>> fn()
        {
            return Core.AdaptGenerator<Tuple<object?>>(fnSteps6);
        }
        global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
        return done.Task;
    }
}
