namespace SealedWhens;

internal class Done<T> : IOutcome<T>
{
    private readonly T value;

    public Done(T value)
    {
        this.value = value;
    }

    public T Value
    {
        get
        {
            return this.value;
        }
    }
}
