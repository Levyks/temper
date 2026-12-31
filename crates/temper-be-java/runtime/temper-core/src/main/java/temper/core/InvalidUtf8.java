package temper.core;

/**
 * What making a string from bytes throws for bytes that aren't valid
 * UTF-8.
 */
@SuppressWarnings("serial")
public final class InvalidUtf8 extends CoreException {
    public InvalidUtf8() {
        super("invalid utf8");
    }
}
