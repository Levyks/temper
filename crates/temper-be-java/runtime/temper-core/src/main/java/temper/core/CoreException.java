package temper.core;

/**
 * The root of core's own declared errors, {@link MissingKey},
 * {@link ParseError}, {@link InvalidCodePoint}, {@link InvalidUtf8}, {@link BrokenPromise}, and
 * {@link BrokenGenerator}, as each library's roots are its errors'
 * (Temper's {@code CoreError}). Core's {@code Error}, any error, is
 * {@link RuntimeException}.
 */
@SuppressWarnings("serial")
public abstract class CoreException extends RuntimeException {
    protected CoreException(String message) {
        super(message);
    }
}
