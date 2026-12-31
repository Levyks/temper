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
    internal static Task<int> Soon(int n)
    {
        TaskCompletionSource<int> pb = new TaskCompletionSource<int>();
        IEnumerable<Tuple<object?>> fnSteps1()
        {
            global::TemperLang.Core.Async.CompletePromise(pb, n);
            yield break;
        }
        IGenerator<Tuple<object?>> fn()
        {
            return Core.AdaptGenerator<Tuple<object?>>(fnSteps1);
        }
        global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
        return pb.Task;
    }

    internal static Task<int> Broken()
    {
        TaskCompletionSource<int> pb = new TaskCompletionSource<int>();
        global::TemperLang.Core.Async.BreakPromise(pb);
        return pb.Task;
    }

    [TestMethod]
    public void AnAsyncBlock()
    {
        Test test = new Test();
        try
        {
            IEnumerable<Tuple<object?>> fnSteps2()
            {
                test.Assert(unchecked(1 + 1) == 2, () => "not shown");
                yield break;
            }
            IGenerator<Tuple<object?>> fn()
            {
                return Core.AdaptGenerator<Tuple<object?>>(fnSteps2);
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
            IEnumerable<Tuple<object?>> fnSteps3()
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
                return Core.AdaptGenerator<Tuple<object?>>(fnSteps3);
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

    [TestMethod]
    public void Awaits()
    {
        Test test = new Test();
        try
        {
            Test t = test;
            t.BeginAwaiting();
            IEnumerable<Tuple<object?>> fnSteps4()
            {
                {
                    Task<int> promise2;
                    int n;
                    Task<int> promise3;
                    int r;
                    try
                    {
                        promise2 = Soon(1);
                    }
                    catch
                    {
                        goto CATCH3;
                    }
                    yield return global::TemperLang.Core.Async.AwakeUpon(promise2);
                    try
                    {
                        n = promise2.Result;
                        {
                            int actual = n;
                            int expected = 1;
                            test.Assert(actual == expected, () => string.Create(CultureInfo.InvariantCulture, $"expected n == ({expected}) not ({actual})"));
                        }
                        promise3 = Soon(n);
                    }
                    catch
                    {
                        goto CATCH3;
                    }
                    yield return global::TemperLang.Core.Async.AwakeUpon(promise3);
                    try
                    {
                        if (!(promise3.Result == 1))
                        {
                            goto ELSE1;
                        }
                    }
                    catch
                    {
                        goto CATCH3;
                    }
                    {
                        Task<int> promise4;
                        int actual;
                        int expected;
                        try
                        {
                            promise4 = Soon(2);
                        }
                        catch
                        {
                            goto CATCH3;
                        }
                        yield return global::TemperLang.Core.Async.AwakeUpon(promise4);
                        try
                        {
                            actual = promise4.Result;
                            expected = 2;
                            test.Assert(actual == expected, () => string.Create(CultureInfo.InvariantCulture, $"expected await soon(2) == ({expected}) not ({actual})"));
                        }
                        catch
                        {
                            goto CATCH3;
                        }
                    }
                    goto END1;
                    ELSE1: ;
                    {
                        try
                        {
                            test.Assert(false, () => "expected false");
                        }
                        catch
                        {
                            goto CATCH3;
                        }
                    }
                    END1: ;
                    {
                        Task<int> promise5;
                        try
                        {
                            try
                            {
                                promise5 = Broken();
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
                        yield return global::TemperLang.Core.Async.AwakeUpon(promise5);
                        try
                        {
                            try
                            {
                                r = promise5.Result;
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
                                r = 5;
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
                        {
                            int actual = r;
                            int expected = 5;
                            test.Assert(actual == expected, () => string.Create(CultureInfo.InvariantCulture, $"expected r == ({expected}) not ({actual})"));
                        }
                        t.EndAwaiting(false);
                    }
                    catch
                    {
                        goto CATCH3;
                    }
                    goto OK3;
                    CATCH3: ;
                    {
                        t.EndAwaiting(true);
                    }
                    OK3: ;
                }
            }
            IGenerator<Tuple<object?>> fn()
            {
                return Core.AdaptGenerator<Tuple<object?>>(fnSteps4);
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
    public void ReturnsAfterAnAwait()
    {
        Test t = new Test();
        try
        {
            Test t2 = t;
            t2.BeginAwaiting();
            IEnumerable<Tuple<object?>> fnSteps5()
            {
                {
                    Task<int> promise6;
                    try
                    {
                        promise6 = Soon(1);
                    }
                    catch
                    {
                        goto CATCH4;
                    }
                    yield return global::TemperLang.Core.Async.AwakeUpon(promise6);
                    try
                    {
                        if (promise6.Result == 1)
                        {
                            t2.EndAwaiting(false);
                            yield break;
                        }
                        t.Assert(false, () => "unreached");
                        t2.EndAwaiting(false);
                    }
                    catch
                    {
                        goto CATCH4;
                    }
                    goto OK4;
                    CATCH4: ;
                    {
                        t2.EndAwaiting(true);
                    }
                    OK4: ;
                }
            }
            IGenerator<Tuple<object?>> fn()
            {
                return Core.AdaptGenerator<Tuple<object?>>(fnSteps5);
            }
            global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
        }
        finally
        {
            global::TemperLang.Core.Async.FinishAsyncWork();
            t.SoftFailToHard();
        }
    }

    [TestMethod]
    public void AwaitsInALoop()
    {
        Test test = new Test();
        try
        {
            Test t = test;
            t.BeginAwaiting();
            IEnumerable<Tuple<object?>> fnSteps6()
            {
                {
                    int sum;
                    int i;
                    try
                    {
                        sum = 0;
                        i = 0;
                    }
                    catch
                    {
                        goto CATCH6;
                    }
                    while (true)
                    {
                        int k;
                        try
                        {
                            if (!(i < 4))
                            {
                                break;
                            }
                            if (i == 1)
                            {
                                i = i + 1;
                                continue;
                            }
                            if (i == 3)
                            {
                                break;
                            }
                        }
                        catch
                        {
                            goto CATCH6;
                        }
                        {
                            Task<int> promise7;
                            try
                            {
                                try
                                {
                                    promise7 = Soon(i);
                                }
                                catch
                                {
                                    goto CATCH5;
                                }
                            }
                            catch
                            {
                                goto CATCH6;
                            }
                            yield return global::TemperLang.Core.Async.AwakeUpon(promise7);
                            try
                            {
                                try
                                {
                                    k = promise7.Result;
                                }
                                catch
                                {
                                    goto CATCH5;
                                }
                                goto OK5;
                            }
                            catch
                            {
                                goto CATCH6;
                            }
                            CATCH5: ;
                            try
                            {
                                {
                                    k = -1;
                                }
                            }
                            catch
                            {
                                goto CATCH6;
                            }
                            OK5: ;
                        }
                        try
                        {
                            {
                                int actual = k;
                                int expected = i;
                                test.Assert(actual == expected, () => string.Create(CultureInfo.InvariantCulture, $"expected k == ({expected}) not ({actual})"));
                            }
                            sum = sum + k;
                            i = i + 1;
                        }
                        catch
                        {
                            goto CATCH6;
                        }
                    }
                    try
                    {
                        {
                            int actual = sum;
                            int expected = 2;
                            test.Assert(actual == expected, () => string.Create(CultureInfo.InvariantCulture, $"expected sum == ({expected}) not ({actual})"));
                        }
                        t.EndAwaiting(false);
                    }
                    catch
                    {
                        goto CATCH6;
                    }
                    goto OK6;
                    CATCH6: ;
                    {
                        t.EndAwaiting(true);
                    }
                    OK6: ;
                }
            }
            IGenerator<Tuple<object?>> fn()
            {
                return Core.AdaptGenerator<Tuple<object?>>(fnSteps6);
            }
            global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
        }
        finally
        {
            global::TemperLang.Core.Async.FinishAsyncWork();
            test.SoftFailToHard();
        }
    }
}
