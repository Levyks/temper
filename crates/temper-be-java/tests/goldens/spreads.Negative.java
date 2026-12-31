package spreads;

@SuppressWarnings("serial")
final class Negative extends SizeException {
    public Negative() {}

    public String getMessage() {
        return "negative";
    }
}
