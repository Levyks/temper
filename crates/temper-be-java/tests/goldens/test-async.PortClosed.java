package test_async;

@SuppressWarnings("serial")
final class PortClosed extends PortException {
    public final int port;

    public PortClosed(int port) {
        this.port = port;
    }

    public String getMessage() {
        return "port closed (port: " + this.port + ")";
    }

    public int getPort() {
        return this.port;
    }
}
