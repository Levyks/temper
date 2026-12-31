namespace AsyncFunctions;

internal class Fixed : ISource
{
    private readonly int n;

    public Fixed(int n)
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
