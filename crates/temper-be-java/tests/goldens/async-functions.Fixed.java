package async_functions;

final class Fixed implements Source {
    public final int n;

    public Fixed(int n) {
        this.n = n;
    }

    public int getN() {
        return this.n;
    }
}
