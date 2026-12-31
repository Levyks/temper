package bytes_host;

@SuppressWarnings("serial")
final class TooMany extends CountException {
    public TooMany() {}

    public String getMessage() {
        return "too many";
    }
}
