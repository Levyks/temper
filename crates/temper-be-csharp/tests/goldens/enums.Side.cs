namespace Enums;

internal class Side
{
    private readonly int ordinal;
    private readonly string name;

    public static Side Left
    {
        get
        {
            return EnumsGlobal.sideLeft;
        }
    }

    public static Side Right
    {
        get
        {
            return EnumsGlobal.sideRight;
        }
    }

    public Side(int ordinal, string name)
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

    public bool Eq(Side other)
    {
        return this.ordinal == other.ordinal;
    }
}
