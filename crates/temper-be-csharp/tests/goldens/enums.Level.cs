namespace Enums;

public class Level : IDescribed
{
    private readonly int ordinal;
    private readonly string name;

    public static Level Low
    {
        get
        {
            return EnumsGlobal.levelLow;
        }
    }

    public static Level Middle
    {
        get
        {
            return EnumsGlobal.levelMiddle;
        }
    }

    public static Level High
    {
        get
        {
            return EnumsGlobal.levelHigh;
        }
    }

    public Level(int ordinal, string name)
    {
        this.ordinal = ordinal;
        this.name = name;
    }

    public int Ordinal
    {
        get
        {
            return this.ordinal;
        }
    }

    public string Name
    {
        get
        {
            return this.name;
        }
    }

    public bool Eq(Level other)
    {
        return this.ordinal == other.ordinal;
    }

    public Level Next()
    {
        Level subject = this;
        if (subject.Eq(Level.Low))
        {
            return Level.Middle;
        }
        else
        {
            return Level.High;
        }
    }

    public string Describe()
    {
        return "level " + this.name;
    }
}
