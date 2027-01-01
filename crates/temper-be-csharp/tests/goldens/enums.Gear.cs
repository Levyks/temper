namespace Enums;

internal class Gear
{
    private readonly int ordinal;
    private readonly string name;

    public static Gear Park
    {
        get
        {
            return EnumsGlobal.gearPark;
        }
    }

    public static Gear Drive
    {
        get
        {
            return EnumsGlobal.gearDrive;
        }
    }

    public Gear(int ordinal, string name)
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

    public bool Eq(Gear other)
    {
        return this.ordinal == other.ordinal;
    }
}
