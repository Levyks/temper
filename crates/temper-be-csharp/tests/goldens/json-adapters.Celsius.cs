using TemperLang.Core;
using TemperLang.Std.Json;

namespace JsonAdapters;

internal class Celsius
{
    private readonly int degrees;

    public Celsius(int degrees)
    {
        this.degrees = degrees;
    }

    public int Degrees
    {
        get
        {
            return this.degrees;
        }
    }

    public void EncodeToJson(IJsonProducer p)
    {
        p.Int32_Value(this.degrees);
    }

    /// <exception cref="JsonException">Where it fails with JsonException.</exception>
    public static Celsius DecodeFromJson(IJsonSyntaxTree t, IInterchangeContext ic)
    {
        int t2;
        try
        {
            t2 = Core.Cast<IJsonNumeric>(t).AsInt32();
        }
        catch (ParseException failure)
        {
            throw new JsonShapeException("expected degrees", failure);
        }
        return new Celsius(t2);
    }

    public static IJsonAdapter<Celsius> JsonAdapter()
    {
        return new CelsiusJsonAdapter();
    }
}
