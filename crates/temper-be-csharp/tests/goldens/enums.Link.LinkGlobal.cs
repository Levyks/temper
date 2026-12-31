namespace Enums.Link;

public static class LinkGlobal
{
    internal static readonly LinkStep linkStepWait;
    internal static readonly LinkStep linkStepSendTest;
    internal static readonly LinkStep linkStepClose;

    static LinkGlobal()
    {
        linkStepWait = new LinkStep(0, "Wait");
        linkStepSendTest = new LinkStep(1, "SendTest");
        linkStepClose = new LinkStep(2, "Close");
    }
}
