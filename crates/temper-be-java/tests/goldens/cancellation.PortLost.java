package cancellation;

@SuppressWarnings("serial")
final class PortLost extends PortException {
    public final int port;

    public PortLost(int port) {
        this.port = port;
    }

    public String getMessage() {
        return "port lost (port: " + this.port + ")";
    }

    public int getPort() {
        return this.port;
    }
}
