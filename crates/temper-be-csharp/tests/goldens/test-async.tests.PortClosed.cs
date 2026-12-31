using System;
using System.Globalization;

namespace TestAsync;

internal sealed class PortClosed : PortException
{
    private readonly int port;

    public PortClosed(int port, Exception? cause = null)
        : base(cause)
    {
        this.port = port;
    }

    public int Port
    {
        get
        {
            return this.port;
        }
    }

    public override string Message
    {
        get
        {
            return "port closed (port: " + this.port.ToString(CultureInfo.InvariantCulture) + ")";
        }
    }
}
