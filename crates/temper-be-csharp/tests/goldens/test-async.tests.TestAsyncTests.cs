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
                        global::TemperLang.Core.Async.CompletePromise(pb, n);
                        return Core.Done<Tuple<object?>>();
                    default:
                        return Core.Done<Tuple<object?>>();
                }
            }
            return Core.AdaptGeneratorFn<Tuple<object?>>((Func<IEnumerable<Tuple<object?>>, IGeneratorResult<Tuple<object?>>>)convertedCoroutine);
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

    /// <exception cref="PortClosed">Where it fails with PortClosed.</exception>
    internal static int Open(int port)
    {
        throw new PortClosed(port);
    }

    [TestMethod]
    public void FailsInAnAsyncBlock()
    {
        Test test = new Test();
        global::System.Exception? failure1 = null;
        try
        {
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
                            test.Assert(unchecked(1 + 1) == 3, () => "failed in async");
                            return Core.Done<Tuple<object?>>();
                        default:
                            return Core.Done<Tuple<object?>>();
                    }
                }
                return Core.AdaptGeneratorFn<Tuple<object?>>((Func<IEnumerable<Tuple<object?>>, IGeneratorResult<Tuple<object?>>>)convertedCoroutine);
            }
            global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
        }
        catch (global::System.Exception e1)
        {
            failure1 = e1;
            throw;
        }
        finally
        {
            global::TemperLang.Core.Async.EndTest(failure1, test.SoftFailToHard);
        }
    }

    [TestMethod]
    public void PassesInAnAsyncBlock()
    {
        Test test = new Test();
        global::System.Exception? failure2 = null;
        try
        {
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
                            test.Assert(unchecked(1 + 1) == 2, () => "not shown");
                            return Core.Done<Tuple<object?>>();
                        default:
                            return Core.Done<Tuple<object?>>();
                    }
                }
                return Core.AdaptGeneratorFn<Tuple<object?>>((Func<IEnumerable<Tuple<object?>>, IGeneratorResult<Tuple<object?>>>)convertedCoroutine);
            }
            global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
        }
        catch (global::System.Exception e2)
        {
            failure2 = e2;
            throw;
        }
        finally
        {
            global::TemperLang.Core.Async.EndTest(failure2, test.SoftFailToHard);
        }
    }

    [TestMethod]
    public void FailsInALaterTurn()
    {
        Test test = new Test();
        global::System.Exception? failure3 = null;
        try
        {
            TaskCompletionSource<int> pb = new TaskCompletionSource<int>();
            IEnumerable<Tuple<object?>> fn()
            {
                int caseIndex = 0;
                int n = 0;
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
                                awaited = pb.Task;
                                caseIndex = 3;
                                global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                                return new ValueResult<Tuple<object?>>(Core.Empty());
                            case 1:
                                n = -1;
                                caseIndex = 2;
                                break;
                            case 2:
                                test.Assert(n == 2, () => "later turn got " + n.ToString(CultureInfo.InvariantCulture));
                                return Core.Done<Tuple<object?>>();
                            case 3:
                                try
                                {
                                    n = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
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
            IEnumerable<Tuple<object?>> fn3()
            {
                int caseIndex = 0;
                IGeneratorResult<Tuple<object?>> convertedCoroutine(IEnumerable<Tuple<object?>> generator)
                {
                    int caseIndexLocal = caseIndex;
                    caseIndex = -1;
                    switch (caseIndexLocal)
                    {
                        case 0:
                            global::TemperLang.Core.Async.CompletePromise(pb, 1);
                            return Core.Done<Tuple<object?>>();
                        default:
                            return Core.Done<Tuple<object?>>();
                    }
                }
                return Core.AdaptGeneratorFn<Tuple<object?>>((Func<IEnumerable<Tuple<object?>>, IGeneratorResult<Tuple<object?>>>)convertedCoroutine);
            }
            global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn3);
        }
        catch (global::System.Exception e3)
        {
            failure3 = e3;
            throw;
        }
        finally
        {
            global::TemperLang.Core.Async.EndTest(failure3, test.SoftFailToHard);
        }
    }

    [TestMethod]
    public void PassesAfterALaterTurn()
    {
        Test test = new Test();
        global::System.Exception? failure4 = null;
        try
        {
            int actual = unchecked(1 + 1);
            int expected = 2;
            test.Assert(actual == expected, () => string.Create(CultureInfo.InvariantCulture, $"expected 1 + 1 == ({expected}) not ({actual})"));
        }
        catch (global::System.Exception e4)
        {
            failure4 = e4;
            throw;
        }
        finally
        {
            global::TemperLang.Core.Async.EndTest(failure4, test.SoftFailToHard);
        }
    }

    [TestMethod]
    public void FailsHardInAnAsyncBlock()
    {
        Test test = new Test();
        global::System.Exception? failure5 = null;
        try
        {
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
                            test.Fail("failed hard in async");
                            throw Core.Panic("panic");
                        default:
                            return Core.Done<Tuple<object?>>();
                    }
                }
                return Core.AdaptGeneratorFn<Tuple<object?>>((Func<IEnumerable<Tuple<object?>>, IGeneratorResult<Tuple<object?>>>)convertedCoroutine);
            }
            global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
        }
        catch (global::System.Exception e5)
        {
            failure5 = e5;
            throw;
        }
        finally
        {
            global::TemperLang.Core.Async.EndTest(failure5, test.SoftFailToHard);
        }
    }

    [TestMethod]
    public void DiesInAnAsyncBlock()
    {
        Test test = new Test();
        global::System.Exception? failure6 = null;
        try
        {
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
                            throw Core.Panic("panic");
                        default:
                            return Core.Done<Tuple<object?>>();
                    }
                }
                return Core.AdaptGeneratorFn<Tuple<object?>>((Func<IEnumerable<Tuple<object?>>, IGeneratorResult<Tuple<object?>>>)convertedCoroutine);
            }
            global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn);
        }
        catch (global::System.Exception e6)
        {
            failure6 = e6;
            throw;
        }
        finally
        {
            global::TemperLang.Core.Async.EndTest(failure6, test.SoftFailToHard);
        }
    }

    [TestMethod]
    public void PassesAfter()
    {
        Test test = new Test();
        global::System.Exception? failure7 = null;
        try
        {
            int actual = unchecked(1 + 1);
            int expected = 2;
            test.Assert(actual == expected, () => string.Create(CultureInfo.InvariantCulture, $"expected 1 + 1 == ({expected}) not ({actual})"));
        }
        catch (global::System.Exception e7)
        {
            failure7 = e7;
            throw;
        }
        finally
        {
            global::TemperLang.Core.Async.EndTest(failure7, test.SoftFailToHard);
        }
    }

    [TestMethod]
    public void WaitsOnNothing()
    {
        Test test = new Test();
        global::System.Exception? failure8 = null;
        try
        {
            TaskCompletionSource<int> never = new TaskCompletionSource<int>();
            IEnumerable<Tuple<object?>> fn()
            {
                int caseIndex = 0;
                int n = 0;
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
                                awaited = never.Task;
                                caseIndex = 3;
                                global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                                return new ValueResult<Tuple<object?>>(Core.Empty());
                            case 1:
                                n = -1;
                                caseIndex = 2;
                                break;
                            case 2:
                                test.Assert(false, () => "ran " + n.ToString(CultureInfo.InvariantCulture));
                                return Core.Done<Tuple<object?>>();
                            case 3:
                                try
                                {
                                    n = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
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
        }
        catch (global::System.Exception e8)
        {
            failure8 = e8;
            throw;
        }
        finally
        {
            global::TemperLang.Core.Async.EndTest(failure8, test.SoftFailToHard);
        }
    }

    [TestMethod]
    public void OwnFailureWins()
    {
        Test test = new Test();
        global::System.Exception? failure9 = null;
        try
        {
            test.Assert(false, () => "soft failure");
            IEnumerable<Tuple<object?>> fn2()
            {
                int caseIndex = 0;
                IGeneratorResult<Tuple<object?>> convertedCoroutine(IEnumerable<Tuple<object?>> generator)
                {
                    int caseIndexLocal = caseIndex;
                    caseIndex = -1;
                    switch (caseIndexLocal)
                    {
                        case 0:
                            test.Fail("async failure");
                            throw Core.Panic("panic");
                        default:
                            return Core.Done<Tuple<object?>>();
                    }
                }
                return Core.AdaptGeneratorFn<Tuple<object?>>((Func<IEnumerable<Tuple<object?>>, IGeneratorResult<Tuple<object?>>>)convertedCoroutine);
            }
            global::TemperLang.Core.Async.LaunchGeneratorAsync((Func<IEnumerable<Tuple<object?>>>)fn2);
            IReadOnlyList<int> ls = Listed.CreateReadOnlyList<int>(1);
            int actual = Listed.Get(ls, 5);
            int expected = 1;
            test.Assert(actual == expected, () => string.Create(CultureInfo.InvariantCulture, $"expected ls[5] == ({expected}) not ({actual})"));
        }
        catch (global::System.Exception e9)
        {
            failure9 = e9;
            throw;
        }
        finally
        {
            global::TemperLang.Core.Async.EndTest(failure9, test.SoftFailToHard);
        }
    }

    [TestMethod]
    public void Awaits()
    {
        Test test = new Test();
        global::System.Exception? failure10 = null;
        try
        {
            Test t = test;
            t.BeginAwaiting();
            IEnumerable<Tuple<object?>> fn()
            {
                int caseIndex = 0;
                int n = 0;
                int actual = 0;
                int expected = 0;
                int actual2 = 0;
                int expected2 = 0;
                int r = 0;
                int actual3 = 0;
                int expected3 = 0;
                BrokenPromise? e = null;
                Task<int>? awaited = null;
                bool t2 = false;
                int t3 = 0;
                Task<int>? awaited2 = null;
                Task<int>? awaited3 = null;
                Task<int>? awaited4 = null;
                IGeneratorResult<Tuple<object?>> convertedCoroutine(IEnumerable<Tuple<object?>> generator)
                {
                    while (true)
                    {
                        int caseIndexLocal = caseIndex;
                        caseIndex = -1;
                        switch (caseIndexLocal)
                        {
                            case 0:
                                awaited = Soon(1);
                                caseIndex = 2;
                                global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                                return new ValueResult<Tuple<object?>>(Core.Empty());
                            case 1:
                                t.EndAwaiting(e!.Message);
                                caseIndex = -1;
                                break;
                            case 2:
                                try
                                {
                                    n = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                                    {
                                        actual = n;
                                        expected = 1;
                                        test.Assert(actual == expected, () => string.Create(CultureInfo.InvariantCulture, $"expected n == ({expected}) not ({actual})"));
                                    }
                                    awaited2 = Soon(n);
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
                                    t3 = global::TemperLang.Core.Async.GetPromiseResult(awaited2!);
                                    t2 = t3 == 1;
                                    if (t2)
                                    {
                                        caseIndex = 4;
                                    }
                                    else
                                    {
                                        caseIndex = 6;
                                    }
                                }
                                catch (BrokenPromise failure)
                                {
                                    e = failure;
                                    caseIndex = 1;
                                    continue;
                                }
                                break;
                            case 4:
                                awaited3 = Soon(2);
                                caseIndex = 7;
                                global::TemperLang.Core.Async.AwakeUpon(awaited3!, generator);
                                return new ValueResult<Tuple<object?>>(Core.Empty());
                            case 5:
                                awaited4 = Broken();
                                caseIndex = 10;
                                global::TemperLang.Core.Async.AwakeUpon(awaited4!, generator);
                                return new ValueResult<Tuple<object?>>(Core.Empty());
                            case 6:
                                {
                                    test.Assert(false, () => "expected false");
                                }
                                caseIndex = 5;
                                break;
                            case 7:
                                try
                                {
                                    actual2 = global::TemperLang.Core.Async.GetPromiseResult(awaited3!);
                                    expected2 = 2;
                                    test.Assert(actual2 == expected2, () => string.Create(CultureInfo.InvariantCulture, $"expected await soon(2) == ({expected2}) not ({actual2})"));
                                }
                                catch (BrokenPromise failure)
                                {
                                    e = failure;
                                    caseIndex = 1;
                                    continue;
                                }
                                caseIndex = 5;
                                break;
                            case 8:
                                r = 5;
                                caseIndex = 9;
                                break;
                            case 9:
                                {
                                    actual3 = r;
                                    expected3 = 5;
                                    test.Assert(actual3 == expected3, () => string.Create(CultureInfo.InvariantCulture, $"expected r == ({expected3}) not ({actual3})"));
                                }
                                t.EndAwaiting(null);
                                caseIndex = -1;
                                break;
                            case 10:
                                try
                                {
                                    r = global::TemperLang.Core.Async.GetPromiseResult(awaited4!);
                                }
                                catch (BrokenPromise)
                                {
                                    caseIndex = 8;
                                    continue;
                                }
                                caseIndex = 9;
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
        catch (global::System.Exception e10)
        {
            failure10 = e10;
            throw;
        }
        finally
        {
            global::TemperLang.Core.Async.EndTest(failure10, test.SoftFailToHard);
        }
    }

    [TestMethod]
    public void ReturnsAfterAnAwait()
    {
        Test t = new Test();
        global::System.Exception? failure11 = null;
        try
        {
            Test t2 = t;
            t2.BeginAwaiting();
            IEnumerable<Tuple<object?>> fn()
            {
                int caseIndex = 0;
                BrokenPromise? e = null;
                bool t3 = false;
                int t4 = 0;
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
                                awaited = Soon(1);
                                caseIndex = 2;
                                global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                                return new ValueResult<Tuple<object?>>(Core.Empty());
                            case 1:
                                t2.EndAwaiting(e!.Message);
                                caseIndex = -1;
                                break;
                            case 2:
                                try
                                {
                                    t4 = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                                    t3 = t4 == 1;
                                    if (t3)
                                    {
                                        caseIndex = 3;
                                    }
                                    else
                                    {
                                        caseIndex = 4;
                                    }
                                }
                                catch (BrokenPromise failure)
                                {
                                    e = failure;
                                    caseIndex = 1;
                                    continue;
                                }
                                break;
                            case 3:
                                t2.EndAwaiting(null);
                                return Core.Done<Tuple<object?>>();
                            case 4:
                                t.Assert(false, () => "unreached");
                                t2.EndAwaiting(null);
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
        }
        catch (global::System.Exception e11)
        {
            failure11 = e11;
            throw;
        }
        finally
        {
            global::TemperLang.Core.Async.EndTest(failure11, t.SoftFailToHard);
        }
    }

    [TestMethod]
    public void ReturnsInAHandler()
    {
        Test test = new Test();
        global::System.Exception? failure12 = null;
        try
        {
            Test t = test;
            t.BeginAwaiting();
            IEnumerable<Tuple<object?>> fn()
            {
                int caseIndex = 0;
                int n = 0;
                int? held = null;
                int m = 0;
                int? held2 = null;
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
                                held = null;
                                caseIndex = 2;
                                break;
                            case 1:
                                if (held == null)
                                {
                                    t.EndAwaiting(null);
                                    return Core.Done<Tuple<object?>>();
                                }
                                else
                                {
                                    n = held!.Value;
                                }
                                held2 = null;
                                caseIndex = 5;
                                break;
                            case 2:
                                awaited = Soon(1);
                                caseIndex = 3;
                                global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                                return new ValueResult<Tuple<object?>>(Core.Empty());
                            case 3:
                                try
                                {
                                    held = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                                }
                                catch (BrokenPromise)
                                {
                                    caseIndex = 1;
                                    continue;
                                }
                                caseIndex = 1;
                                break;
                            case 4:
                                if (held2 == null)
                                {
                                    t.EndAwaiting(null);
                                    return Core.Done<Tuple<object?>>();
                                }
                                else
                                {
                                    m = held2!.Value;
                                }
                                test.Assert(false, () => string.Create(CultureInfo.InvariantCulture, $"went on {n} {m}"));
                                t.EndAwaiting(null);
                                return Core.Done<Tuple<object?>>();
                            case 5:
                                awaited2 = Broken();
                                caseIndex = 6;
                                global::TemperLang.Core.Async.AwakeUpon(awaited2!, generator);
                                return new ValueResult<Tuple<object?>>(Core.Empty());
                            case 6:
                                try
                                {
                                    held2 = global::TemperLang.Core.Async.GetPromiseResult(awaited2!);
                                }
                                catch (BrokenPromise)
                                {
                                    caseIndex = 4;
                                    continue;
                                }
                                caseIndex = 4;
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
        catch (global::System.Exception e12)
        {
            failure12 = e12;
            throw;
        }
        finally
        {
            global::TemperLang.Core.Async.EndTest(failure12, test.SoftFailToHard);
        }
    }

    [TestMethod]
    public void AwaitsInALoop()
    {
        Test test = new Test();
        global::System.Exception? failure13 = null;
        try
        {
            Test t = test;
            t.BeginAwaiting();
            IEnumerable<Tuple<object?>> fn()
            {
                int caseIndex = 0;
                int sum = 0;
                int i = 0;
                int k = 0;
                int actual = 0;
                int expected = 0;
                int actual2 = 0;
                int expected2 = 0;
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
                                caseIndex = 1;
                                break;
                            case 1:
                                if (i < 4)
                                {
                                    caseIndex = 2;
                                }
                                else
                                {
                                    caseIndex = 3;
                                }
                                break;
                            case 2:
                                if (i == 1)
                                {
                                    i = i + 1;
                                    caseIndex = 1;
                                    continue;
                                }
                                if (i == 3)
                                {
                                    caseIndex = 3;
                                    continue;
                                }
                                caseIndex = 6;
                                break;
                            case 3:
                                {
                                    actual2 = sum;
                                    expected2 = 2;
                                    test.Assert(actual2 == expected2, () => string.Create(CultureInfo.InvariantCulture, $"expected sum == ({expected2}) not ({actual2})"));
                                }
                                t.EndAwaiting(null);
                                return Core.Done<Tuple<object?>>();
                            case 4:
                                k = -1;
                                caseIndex = 5;
                                break;
                            case 5:
                                {
                                    actual = k;
                                    expected = i;
                                    bool boolean = actual == expected;
                                    int actual31 = actual;
                                    int expected31 = expected;
                                    test.Assert(boolean, () => string.Create(CultureInfo.InvariantCulture, $"expected k == ({expected31}) not ({actual31})"));
                                }
                                sum = sum + k;
                                i = i + 1;
                                caseIndex = 1;
                                break;
                            case 6:
                                awaited = Soon(i);
                                caseIndex = 7;
                                global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                                return new ValueResult<Tuple<object?>>(Core.Empty());
                            case 7:
                                try
                                {
                                    k = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                                }
                                catch (BrokenPromise)
                                {
                                    caseIndex = 4;
                                    continue;
                                }
                                caseIndex = 5;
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
        catch (global::System.Exception e13)
        {
            failure13 = e13;
            throw;
        }
        finally
        {
            global::TemperLang.Core.Async.EndTest(failure13, test.SoftFailToHard);
        }
    }

    [TestMethod]
    public void FailsAfterAnAwait()
    {
        Test test = new Test();
        global::System.Exception? failure14 = null;
        try
        {
            Test t = test;
            t.BeginAwaiting();
            IEnumerable<Tuple<object?>> fn()
            {
                int caseIndex = 0;
                int n = 0;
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
                                awaited = Soon(1);
                                caseIndex = 2;
                                global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                                return new ValueResult<Tuple<object?>>(Core.Empty());
                            case 1:
                                t.EndAwaiting(e!.Message);
                                caseIndex = -1;
                                break;
                            case 2:
                                try
                                {
                                    n = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                                    test.Assert(n == 2, () => "own await got " + n.ToString(CultureInfo.InvariantCulture));
                                    t.EndAwaiting(null);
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
        }
        catch (global::System.Exception e14)
        {
            failure14 = e14;
            throw;
        }
        finally
        {
            global::TemperLang.Core.Async.EndTest(failure14, test.SoftFailToHard);
        }
    }

    [TestMethod]
    public void FailsHardAfterAnAwait()
    {
        Test test = new Test();
        global::System.Exception? failure15 = null;
        try
        {
            Test t = test;
            t.BeginAwaiting();
            IEnumerable<Tuple<object?>> fn()
            {
                int caseIndex = 0;
                int n = 0;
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
                                awaited = Soon(1);
                                caseIndex = 2;
                                global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                                return new ValueResult<Tuple<object?>>(Core.Empty());
                            case 1:
                                t.EndAwaiting(e!.Message);
                                caseIndex = -1;
                                break;
                            case 2:
                                try
                                {
                                    n = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                                    test.AssertHard(n == 2, () => "own hard got " + n.ToString(CultureInfo.InvariantCulture));
                                    test.Assert(false, () => "went on");
                                    t.EndAwaiting(null);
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
        }
        catch (global::System.Exception e15)
        {
            failure15 = e15;
            throw;
        }
        finally
        {
            global::TemperLang.Core.Async.EndTest(failure15, test.SoftFailToHard);
        }
    }

    [TestMethod]
    public void AwaitsABrokenPromise()
    {
        Test test = new Test();
        global::System.Exception? failure16 = null;
        try
        {
            Test t = test;
            t.BeginAwaiting();
            IEnumerable<Tuple<object?>> fn()
            {
                int caseIndex = 0;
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
                                t.EndAwaiting(e!.Message);
                                caseIndex = -1;
                                break;
                            case 2:
                                try
                                {
                                    global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                                    test.Assert(false, () => "went on");
                                    t.EndAwaiting(null);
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
        }
        catch (global::System.Exception e16)
        {
            failure16 = e16;
            throw;
        }
        finally
        {
            global::TemperLang.Core.Async.EndTest(failure16, test.SoftFailToHard);
        }
    }

    [TestMethod]
    public void ThrowsAfterAnAwait()
    {
        Test test = new Test();
        global::System.Exception? failure17 = null;
        try
        {
            Test t = test;
            t.BeginAwaiting();
            IEnumerable<Tuple<object?>> fn()
            {
                int caseIndex = 0;
                int n = 0;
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
                                awaited = Soon(1);
                                caseIndex = 2;
                                global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                                return new ValueResult<Tuple<object?>>(Core.Empty());
                            case 1:
                                t.EndAwaiting(e!.Message);
                                caseIndex = -1;
                                break;
                            case 2:
                                try
                                {
                                    n = global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                                    Open(n);
                                    test.Assert(false, () => "went on");
                                    t.EndAwaiting(null);
                                }
                                catch (Exception failure) when (failure is CoreException || failure is PortException)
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
        }
        catch (global::System.Exception e17)
        {
            failure17 = e17;
            throw;
        }
        finally
        {
            global::TemperLang.Core.Async.EndTest(failure17, test.SoftFailToHard);
        }
    }

    [TestMethod]
    public void NeverEnds()
    {
        Test test = new Test();
        global::System.Exception? failure18 = null;
        try
        {
            Test t = test;
            t.BeginAwaiting();
            IEnumerable<Tuple<object?>> fn()
            {
                int caseIndex = 0;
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
                                awaited = new TaskCompletionSource<int>().Task;
                                caseIndex = 2;
                                global::TemperLang.Core.Async.AwakeUpon(awaited!, generator);
                                return new ValueResult<Tuple<object?>>(Core.Empty());
                            case 1:
                                t.EndAwaiting(e!.Message);
                                caseIndex = -1;
                                break;
                            case 2:
                                try
                                {
                                    global::TemperLang.Core.Async.GetPromiseResult(awaited!);
                                    test.Assert(false, () => "went on");
                                    t.EndAwaiting(null);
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
        }
        catch (global::System.Exception e18)
        {
            failure18 = e18;
            throw;
        }
        finally
        {
            global::TemperLang.Core.Async.EndTest(failure18, test.SoftFailToHard);
        }
    }
}
