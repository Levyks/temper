namespace Enums.Link;

public class LinkStep
{
    private readonly int ordinal;
    private readonly string name;

    public static LinkStep Wait
    {
        get
        {
            return LinkGlobal.linkStepWait;
        }
    }

    public static LinkStep SendTest
    {
        get
        {
            return LinkGlobal.linkStepSendTest;
        }
    }

    public static LinkStep Close
    {
        get
        {
            return LinkGlobal.linkStepClose;
        }
    }

    public LinkStep(int ordinal, string name)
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

    public bool Eq(LinkStep other)
    {
        return this.ordinal == other.ordinal;
    }

    public bool Ends
    {
        get
        {
            return this.Eq(LinkStep.Close);
        }
    }

    public static LinkStep? FromCode(int code)
    {
        if (code == 0)
        {
            return LinkStep.Wait;
        }
        else if (code == 1)
        {
            return LinkStep.SendTest;
        }
        else if (code == 2)
        {
            return LinkStep.Close;
        }
        else
        {
            return null;
        }
    }
}
