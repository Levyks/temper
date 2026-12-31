namespace AsyncFunctions;

internal class Asked : ISource
{
    private readonly int n;

    public Asked(int n)
    {
        this.n = n;
    }

    public int N
    {
        get
        {
            return this.n;
        }
    }
}
