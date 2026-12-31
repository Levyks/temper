namespace Enums;

internal class Word
{
    private readonly int ordinal;
    private readonly string name;

    public static Word None
    {
        get
        {
            return EnumsGlobal.wordNone;
        }
    }

    public static Word Default
    {
        get
        {
            return EnumsGlobal.wordDefault;
        }
    }

    public static Word True
    {
        get
        {
            return EnumsGlobal.wordTrue;
        }
    }

    public static Word Self
    {
        get
        {
            return EnumsGlobal.wordSelf;
        }
    }

    public Word(int ordinal, string name)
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

    public bool Eq(Word other)
    {
        return this.ordinal == other.ordinal;
    }
}
