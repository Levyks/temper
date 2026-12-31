namespace SealedWhens;

internal class Failed<T> : IOutcome<T>
{
    private readonly string why;

    public Failed(string why)
    {
        this.why = why;
    }

    public string Why
    {
        get
        {
            return this.why;
        }
    }
}
