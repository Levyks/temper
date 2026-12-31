package async_functions;

final class Asked implements Source {
    public final int n;

    public Asked(int n) {
        this.n = n;
    }

    public int getN() {
        return this.n;
    }
}
