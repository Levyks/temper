using Microsoft.VisualStudio.TestTools.UnitTesting;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Threading.Tasks;
using TemperLang.Core;
using TemperLang.Std.Testing;

namespace TestAsync;

[TestClass]
public class TestAsyncTests
{
    [TestMethod]
    public void AnAsyncBlock()
    {
        Test test = new Test();
        try
        {
            IEnumerable<Tuple<object?>> fnSteps1()
            {
                test.Assert(unchecked(1 + 1) == 2, () => "not shown");
                yield break;
            }
            IGenerator<Tuple<object?>> fn()
            {
                return Core.AdaptGenerator<Tuple<object?>>(fnSteps1);
            }
            global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
        }
        finally
        {
            global::TemperLang.Core.Async.FinishAsyncWork();
            test.SoftFailToHard();
        }
    }

    [TestMethod]
    public void ALaterTurn()
    {
        Test test = new Test();
        try
        {
            TaskCompletionSource<int> pb = new TaskCompletionSource<int>();
            IEnumerable<Tuple<object?>> fnSteps2()
            {
                int n;
                {
                    Task<int> promise1;
                    try
                    {
                        promise1 = pb.Task;
                    }
                    catch
                    {
                        goto CATCH1;
                    }
                    yield return global::TemperLang.Core.Async.AwakeUpon(promise1);
                    try
                    {
                        n = promise1.Result;
                    }
                    catch
                    {
                        goto CATCH1;
                    }
                    goto OK1;
                    CATCH1: ;
                    {
                        n = -1;
                    }
                    OK1: ;
                }
                test.Assert(n == 1, () => "later turn got " + n.ToString(CultureInfo.InvariantCulture));
            }
            IGenerator<Tuple<object?>> fn()
            {
                return Core.AdaptGenerator<Tuple<object?>>(fnSteps2);
            }
            global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
            IEnumerable<Tuple<object?>> fn3Steps1()
            {
                global::TemperLang.Core.Async.CompletePromise(pb, 1);
                yield break;
            }
            IGenerator<Tuple<object?>> fn3()
            {
                return Core.AdaptGenerator<Tuple<object?>>(fn3Steps1);
            }
            global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn3);
        }
        finally
        {
            global::TemperLang.Core.Async.FinishAsyncWork();
            test.SoftFailToHard();
        }
    }
}
