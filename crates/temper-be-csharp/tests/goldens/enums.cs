using Enums.Link;
using System.Collections.Generic;
using System.Globalization;
using TemperLang.Core;

namespace Enums;

public static class EnumsGlobal
{
    internal static readonly Level levelLow;
    internal static readonly Level levelMiddle;
    internal static readonly Level levelHigh;
    internal static readonly Word wordNone;
    internal static readonly Word wordDefault;
    internal static readonly Word wordTrue;
    internal static readonly Word wordSelf;
    internal static readonly Side sideLeft;
    internal static readonly Side sideRight;
    internal static readonly Gear gearPark;
    internal static readonly Gear gearDrive;

    internal static string Say(IDescribed d)
    {
        return d.Describe();
    }

    internal static string Act(LinkStep a)
    {
        if (a.Eq(LinkStep.Wait) || a.Eq(LinkStep.SendTest))
        {
            return "keep " + a.Name;
        }
        else if (a.Eq(LinkStep.Close))
        {
            return "close";
        }
        else
        {
            throw Core.Panic("panic");
        }
    }

    internal static string Local()
    {
        return sideLeft.Name + " " + sideRight.Ordinal.ToString(CultureInfo.InvariantCulture);
    }

    static EnumsGlobal()
    {
        ILoggingConsole console = Support.Logging.LoggingConsoleFactory.CreateConsole("Enums");
        levelLow = new Level(0, "Low");
        levelMiddle = new Level(1, "Middle");
        levelHigh = new Level(2, "High");
        wordNone = new Word(0, "None");
        wordDefault = new Word(1, "Default");
        wordTrue = new Word(2, "True");
        wordSelf = new Word(3, "Self");
        sideLeft = new Side(0, "Left");
        sideRight = new Side(1, "Right");
        gearPark = new Gear(0, "Park");
        gearDrive = new Gear(1, "Drive");
        IReadOnlyList<Level> levels = Listed.CreateReadOnlyList<Level>(levelHigh, levelLow);
        console.Log(Listed.Join(levels, " ", (Level l) => l.Name + "=" + l.Ordinal.ToString(CultureInfo.InvariantCulture)));
        console.Log((Listed.Get(levels, 1).Eq(levelLow) ? "true" : "false") + " " + (Listed.Get(levels, 0).Eq(levelLow) ? "true" : "false") + " " + (!Listed.Get(levels, 0).Eq(levelLow) ? "true" : "false"));
        console.Log(Say(levelLow) + ", " + Say(levelLow.Next()) + ", " + Say(levelMiddle.Next()));
        console.Log(Act(LinkStep.SendTest) + " " + Act(LinkStep.Close) + " " + (LinkStep.Close.Ends ? "true" : "false") + " " + (LinkStep.Wait.Ends ? "true" : "false"));
        LinkStep? found = LinkStep.FromCode(1);
        LinkStep? missing = LinkStep.FromCode(9);
        console.Log((found != null ? found.Name : "?") + " " + (missing == null ? "true" : "false"));
        console.Log(wordNone.Name + " " + wordDefault.Ordinal.ToString(CultureInfo.InvariantCulture) + " " + (wordTrue.Eq(wordSelf) ? "true" : "false") + " " + Local());
        console.Log(gearPark.Eq(gearDrive) ? "true" : "false");
    }
}
