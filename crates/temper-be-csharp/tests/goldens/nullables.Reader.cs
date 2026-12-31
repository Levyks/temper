namespace Nullables;

internal class Reader
{
    private int position;

    public Reader(int position)
    {
        this.position = position;
    }

    public int Position
    {
        get
        {
            return this.position;
        }
        set
        {
            this.position = value;
        }
    }

    /// <exception cref="Negative">Where it fails with Negative.</exception>
    public int Read(int n)
    {
        this.position = this.position + 1;
        return NullablesGlobal.Positive(n);
    }
}
