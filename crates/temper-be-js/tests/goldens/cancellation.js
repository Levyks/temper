import {
  BrokenPromise,
  PromiseBuilder,
  adaptAwaiter,
  errorCause,
  namedErrors,
  runAsync,
} from "@temperlang/core";
import {
  CancelSource,
  CancelToken,
  Cancelled,
  cancellable,
} from "@temperlang/std/cancellation";

/**
 * @param {CancelToken} token
 * @returns {string}
 */
function checked(token) {
  try {
    token.check();
    return "goes on";
  } catch (e) {
    if (!(e instanceof Cancelled)) throw e;
    return `stops: ${/** @type {Error} */ (/** @type {unknown} */ (e)).message}`;
  }
}

/** @returns {Promise<number>} */
function lost() {
  /** @type {import("@temperlang/core/async.js").PromiseBuilder<number>} */
  const done = new PromiseBuilder();
  /**
   * @param {(p: Promise<unknown>) => void} doAwait
   * @returns {Generator<any>}
   */
  function* fn(doAwait) {
    try {
      throw new PortLost(3);
    } catch (e) {
      if (!(e instanceof PortLost)) throw e;
      done.breakWith(e);
    }
  }
  runAsync(adaptAwaiter(fn));
  return done.promise;
}

/**
 * @param {Promise<number>} p
 * @returns {Promise<string>}
 */
function why(p) {
  /** @type {import("@temperlang/core/async.js").PromiseBuilder<string>} */
  const done = new PromiseBuilder();
  /**
   * @param {(p: Promise<unknown>) => void} doAwait
   * @returns {Generator<any>}
   */
  function* fn(doAwait) {
    /** @type {string} */
    let value;
    try {
      value = `gave ${yield doAwait(p)}`;
    } catch (e) {
      if (!(e instanceof BrokenPromise)) throw e;
      const cause = errorCause(/** @type {Error} */ (/** @type {unknown} */ (e)));
      value = cause != null && cause instanceof Cancelled ? "was cancelled" : cause != null && cause instanceof PortLost ? `lost port ${/** @type {PortLost} */ (/** @type {unknown} */ (cause)).port}` : "no reason";
    }
    done.complete(value);
  }
  runAsync(adaptAwaiter(fn));
  return done.promise;
}

class PortError extends Error {}

namedErrors(PortError);

class PortLost extends PortError {
  /** @type {number} */
  #port;

  /** @param {number} port */
  constructor(port) {
    super();
    this.#port = port;
  }

  /** @returns {number} */
  get port() {
    return this.#port;
  }

  /** @returns {string} */
  get message() {
    return `port lost (port: ${this.#port})`;
  }
}

const source = new CancelSource();
const token = source.token;
console.log(`cancelled ${token.isCancelled}`);

function fn() {
  console.log("one");
}

token.onCancel(fn);

function fn2() {
  console.log("not shown");
}

const gone = token.onCancel(fn2);

function fn3() {
  console.log(`three ${token.isCancelled}`);
  function fn4() {
    console.log("nested, at once");
  }
  token.onCancel(fn4);
}

token.onCancel(fn3);
gone.remove();
gone.remove();
console.log(checked(token));
/** @type {import("@temperlang/core/async.js").PromiseBuilder<number>} */
const quick = new PromiseBuilder();
/** @type {import("@temperlang/core/async.js").PromiseBuilder<number>} */
const slow = new PromiseBuilder();
/** @type {import("@temperlang/core/async.js").PromiseBuilder<number>} */
const stuck = new PromiseBuilder();
const other = new CancelSource();

/**
 * @param {(p: Promise<unknown>) => void} doAwait
 * @returns {Generator<any>}
 */
function* fn4(doAwait) {
  /** @type {number} */
  let t$0;
  try {
    t$0 = yield doAwait(cancellable(quick.promise, other.token));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$0 = -1;
  }
  console.log(`quick ${t$0}`);
  /** @type {number} */
  let t$1;
  try {
    t$1 = yield doAwait(cancellable(stuck.promise, token));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$1 = -1;
  }
  console.log(`stuck ${t$1}`);
  /** @type {number} */
  let t$2;
  try {
    t$2 = yield doAwait(cancellable(slow.promise, token));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$2 = -1;
  }
  console.log(`slow ${t$2}`);
  /** @type {string} */
  let t$3;
  try {
    t$3 = yield doAwait(why(cancellable(slow.promise, token)));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$3 = "?";
  }
  console.log(t$3);
  /** @type {string} */
  let t$4;
  try {
    t$4 = yield doAwait(why(cancellable(lost(), other.token)));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$4 = "?";
  }
  console.log(t$4);
}

runAsync(adaptAwaiter(fn4));

/**
 * @param {(p: Promise<unknown>) => void} doAwait
 * @returns {Generator<any>}
 */
function* fn5(doAwait) {
  quick.complete(1);
  /** @type {number} */
  let got;
  try {
    got = yield doAwait(quick.promise);
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    got = 0;
  }
  console.log(`got ${got}`);
  source.cancel();
  source.cancel();
  console.log(checked(token));
  function fn6() {
    console.log("late, at once");
  }
  token.onCancel(fn6);
  slow.complete(9);
  stuck.complete(9);
}

runAsync(adaptAwaiter(fn5));
