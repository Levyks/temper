import {
  BrokenPromise,
  CoreError,
  PromiseBuilder,
  adaptAwaiter,
  errorCause,
  markAbstract,
  namedErrors,
  panic,
  runAsync,
  type,
  unimplementedMethod,
} from "@temperlang/core";

/**
 * @param {Port} port
 * @param {number} n
 * @returns {Promise<number>}
 */
export function askTwice(port, n) {
  /** @type {import("@temperlang/core/async.js").PromiseBuilder<number>} */
  const done = new PromiseBuilder();
  /**
   * @param {(p: Promise<unknown>) => void} doAwait
   * @returns {Generator<any>}
   */
  function* fn(doAwait) {
    try {
      /** @type {number} */
      let t$0;
      {
        const first = yield doAwait(port.ask(n));
        t$0 = yield doAwait(port.ask(first));
      }
      const value = t$0;
      done.complete(value);
    } catch (e) {
      if (!(e instanceof BrokenPromise)) throw e;
      done.breakWith(/** @type {Error} */ (/** @type {unknown} */ (e)));
    }
  }
  runAsync(adaptAwaiter(fn));
  return done.promise;
}

/**
 * @param {Port} port
 * @param {number} n
 * @returns {Promise<string>}
 */
function describe(port, n) {
  /** @type {import("@temperlang/core/async.js").PromiseBuilder<string>} */
  const done = new PromiseBuilder();
  /**
   * @param {(p: Promise<unknown>) => void} doAwait
   * @returns {Generator<any>}
   */
  function* fn(doAwait) {
    if (n === 0) {
      done.complete("zero");
      return;
    }
    /** @type {number} */
    let r;
    try {
      r = yield doAwait(port.ask(n));
    } catch (e$) {
      if (!(e$ instanceof BrokenPromise)) throw e$;
      r = -1;
    }
    if (r < 0) {
      done.complete("failed");
      return;
    } else {
      done.complete(`got ${r}`);
      return;
    }
  }
  runAsync(adaptAwaiter(fn));
  return done.promise;
}

/**
 * @param {Source} source
 * @param {Port} port
 * @returns {Promise<number>}
 */
function read(source, port) {
  /** @type {import("@temperlang/core/async.js").PromiseBuilder<number>} */
  const done = new PromiseBuilder();
  /**
   * @param {(p: Promise<unknown>) => void} doAwait
   * @returns {Generator<any>}
   */
  function* fn(doAwait) {
    try {
      /** @type {number} */
      let value;
      if (source instanceof Asked) {
        done.complete(yield doAwait(port.ask(/** @type {Asked} */ (/** @type {unknown} */ (source)).n)));
        return;
      } else {
        value = source instanceof Fixed ? /** @type {Fixed} */ (/** @type {unknown} */ (source)).n : panic();
      }
      done.complete(value);
    } catch (e) {
      if (!(e instanceof BrokenPromise)) throw e;
      done.breakWith(/** @type {Error} */ (/** @type {unknown} */ (e)));
    }
  }
  runAsync(adaptAwaiter(fn));
  return done.promise;
}

/**
 * @param {Port} port
 * @returns {Promise<number>}
 */
function total(port) {
  /** @type {import("@temperlang/core/async.js").PromiseBuilder<number>} */
  const done = new PromiseBuilder();
  /**
   * @param {(p: Promise<unknown>) => void} doAwait
   * @returns {Generator<any>}
   */
  function* fn(doAwait) {
    try {
      /** @type {number} */
      let t$1;
      {
        let sum = 0;
        let i = 0;
        while (i < 4) {
          if (i === 2) {
            i = (i + 1) | 0;
            continue;
          }
          const one = yield doAwait(port.ask(i));
          sum = (sum + one) | 0;
          i = (i + 1) | 0;
        }
        t$1 = sum;
      }
      const value = t$1;
      done.complete(value);
    } catch (e) {
      if (!(e instanceof BrokenPromise)) throw e;
      done.breakWith(/** @type {Error} */ (/** @type {unknown} */ (e)));
    }
  }
  runAsync(adaptAwaiter(fn));
  return done.promise;
}

/**
 * @template T
 * @param {T} x
 * @returns {Promise<T>}
 */
function later(x) {
  /** @type {import("@temperlang/core/async.js").PromiseBuilder<T>} */
  const done = new PromiseBuilder();
  /**
   * @param {(p: Promise<unknown>) => void} doAwait
   * @returns {Generator<any>}
   */
  function* fn(doAwait) {
    const value = x;
    done.complete(value);
  }
  runAsync(adaptAwaiter(fn));
  return done.promise;
}

/**
 * @param {Port} port
 * @returns {Promise<number>}
 */
function deep(port) {
  /** @type {import("@temperlang/core/async.js").PromiseBuilder<number>} */
  const done = new PromiseBuilder();
  /**
   * @param {(p: Promise<unknown>) => void} doAwait
   * @returns {Generator<any>}
   */
  function* fn(doAwait) {
    try {
      const value = yield doAwait(askTwice(port, -7));
      done.complete(value);
    } catch (e) {
      if (!(e instanceof BrokenPromise)) throw e;
      done.breakWith(/** @type {Error} */ (/** @type {unknown} */ (e)));
    }
  }
  runAsync(adaptAwaiter(fn));
  return done.promise;
}

/**
 * @param {number} n
 * @returns {number}
 * @throws {Negative}
 */
function half(n) {
  if (n < 0) {
    throw new Negative(n);
  }
  return (n / 2) | 0;
}

/**
 * @param {number} n
 * @returns {Promise<number>}
 */
function halved(n) {
  /** @type {import("@temperlang/core/async.js").PromiseBuilder<number>} */
  const done = new PromiseBuilder();
  /**
   * @param {(p: Promise<unknown>) => void} doAwait
   * @returns {Generator<any>}
   */
  function* fn(doAwait) {
    try {
      const value = half(n);
      done.complete(value);
    } catch (e) {
      if (!(e instanceof Negative)) throw e;
      done.breakWith(e);
    }
  }
  runAsync(adaptAwaiter(fn));
  return done.promise;
}

/** @returns {Promise<number>} */
function broken() {
  /** @type {import("@temperlang/core/async.js").PromiseBuilder<number>} */
  const done = new PromiseBuilder();
  done.breakPromise();
  return done.promise;
}

/** @returns {Promise<number>} */
function through() {
  /** @type {import("@temperlang/core/async.js").PromiseBuilder<number>} */
  const done = new PromiseBuilder();
  /**
   * @param {(p: Promise<unknown>) => void} doAwait
   * @returns {Generator<any>}
   */
  function* fn(doAwait) {
    try {
      const value = yield doAwait(broken());
      done.complete(value);
    } catch (e) {
      if (!(e instanceof BrokenPromise)) throw e;
      done.breakWith(/** @type {Error} */ (/** @type {unknown} */ (e)));
    }
  }
  runAsync(adaptAwaiter(fn));
  return done.promise;
}

/**
 * @param {BrokenPromise} e
 * @returns {string}
 */
function why(e) {
  const cause = errorCause(/** @type {Error} */ (/** @type {unknown} */ (e)));
  if (cause != null && cause instanceof Negative) {
    return `negative ${/** @type {Negative} */ (/** @type {unknown} */ (cause)).n}`;
  } else {
    const subject = cause == null ? null : cause.message;
    if (subject == null) {
      return "none";
    } else {
      return subject;
    }
  }
}

/**
 * @param {Promise<number>} p
 * @returns {Promise<string>}
 */
function explain(p) {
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
      value = why(e);
    }
    done.complete(value);
  }
  runAsync(adaptAwaiter(fn));
  return done.promise;
}

/**
 * @param {Port} port
 * @param {number} n
 * @returns {Promise<readonly number[]>}
 */
function search(port, n) {
  /** @type {import("@temperlang/core/async.js").PromiseBuilder<readonly number[]>} */
  const done = new PromiseBuilder();
  /**
   * @param {(p: Promise<unknown>) => void} doAwait
   * @returns {Generator<any>}
   */
  function* fn(doAwait) {
    try {
      let i = 1;
      while (i < 3) {
        const got = yield doAwait(port.ask(i));
        if (got === n) {
          done.complete(Object.freeze([i]));
          return;
        }
        i = (i + 1) | 0;
      }
      throw new Negative(-n | 0);
    } catch (e) {
      if (!(e instanceof CoreError || e instanceof AskError)) throw e;
      done.breakWith(e);
    }
  }
  runAsync(adaptAwaiter(fn));
  return done.promise;
}

/**
 * @param {number} n
 * @returns {readonly number[]}
 * @throws {Negative}
 */
function sure(n) {
  if (n > 0) {
    return Object.freeze([n]);
  }
  throw new Negative(n);
}

/**
 * @param {Port} port
 * @param {number} n
 * @returns {Promise<number>}
 */
function found(port, n) {
  /** @type {import("@temperlang/core/async.js").PromiseBuilder<number>} */
  const done = new PromiseBuilder();
  /**
   * @param {(p: Promise<unknown>) => void} doAwait
   * @returns {Generator<any>}
   */
  function* fn(doAwait) {
    /** @type {number} */
    let value;
    try {
      value = (yield doAwait(search(port, n))).length;
    } catch (e) {
      if (!(e instanceof BrokenPromise)) throw e;
      const cause = errorCause(/** @type {Error} */ (/** @type {unknown} */ (e)));
      value = cause != null && cause instanceof Negative ? /** @type {Negative} */ (/** @type {unknown} */ (cause)).n : 0;
    }
    done.complete(value);
  }
  runAsync(adaptAwaiter(fn));
  return done.promise;
}

export class Port extends type() {
  /**
   * @param {number} n
   * @returns {Promise<number>}
   */
  ask(n) {
    return unimplementedMethod("Port.ask");
  }
}

markAbstract(Port, "ask");

export class AskError extends Error {}

namedErrors(AskError);

export class Negative extends AskError {
  /** @type {number} */
  #n;

  /** @param {number} n */
  constructor(n) {
    super();
    this.#n = n;
  }

  /** @returns {number} */
  get n() {
    return this.#n;
  }

  /** @returns {string} */
  get message() {
    return `negative (n: ${this.#n})`;
  }
}

export class Doubler extends type(Port) {
  /** @type {number} */
  #calls;

  constructor() {
    super();
    this.#calls = 0;
  }

  /** @returns {number} */
  get calls() {
    return this.#calls;
  }

  /** @param {number} value */
  set calls(value) {
    this.#calls = value;
  }

  /**
   * @param {number} n
   * @returns {Promise<number>}
   */
  ask(n) {
    const self = this;
    /** @type {import("@temperlang/core/async.js").PromiseBuilder<number>} */
    const done = new PromiseBuilder();
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn(doAwait) {
      try {
        /** @type {number} */
        let t$2;
        {
          self.#calls = (self.#calls + 1) | 0;
          if (n < 0) {
            throw new Negative(n);
          }
          t$2 = Math.imul(n, 2);
        }
        const value = t$2;
        done.complete(value);
      } catch (e) {
        if (!(e instanceof Negative)) throw e;
        done.breakWith(e);
      }
    }
    runAsync(adaptAwaiter(fn));
    return done.promise;
  }
}

class Source extends type() {}

class Fixed extends type(Source) {
  /** @type {number} */
  #n;

  /** @param {number} n */
  constructor(n) {
    super();
    this.#n = n;
  }

  /** @returns {number} */
  get n() {
    return this.#n;
  }
}

class Asked extends type(Source) {
  /** @type {number} */
  #n;

  /** @param {number} n */
  constructor(n) {
    super();
    this.#n = n;
  }

  /** @returns {number} */
  get n() {
    return this.#n;
  }
}

const doubler = new Doubler();

/**
 * @param {(p: Promise<unknown>) => void} doAwait
 * @returns {Generator<any>}
 */
function* fn(doAwait) {
  /** @type {number} */
  let t$3;
  try {
    t$3 = yield doAwait(askTwice(doubler, 3));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$3 = -1;
  }
  console.log(`twice ${t$3}`);
  /** @type {number} */
  let t$4;
  try {
    t$4 = yield doAwait(askTwice(doubler, -3));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$4 = -1;
  }
  console.log(`fails ${t$4}`);
  /** @type {string} */
  let t$5;
  try {
    t$5 = yield doAwait(describe(doubler, 0));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$5 = "?";
  }
  console.log(t$5);
  /** @type {string} */
  let t$6;
  try {
    t$6 = yield doAwait(describe(doubler, 1));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$6 = "?";
  }
  console.log(t$6);
  /** @type {string} */
  let t$7;
  try {
    t$7 = yield doAwait(describe(doubler, -1));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$7 = "?";
  }
  console.log(t$7);
  /** @type {number} */
  let t$8;
  try {
    t$8 = yield doAwait(read(new Asked(5), doubler));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$8 = -1;
  }
  console.log(`asked ${t$8}`);
  /** @type {number} */
  let t$9;
  try {
    t$9 = yield doAwait(read(new Fixed(5), doubler));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$9 = -1;
  }
  console.log(`fixed ${t$9}`);
  /** @type {number} */
  let t$10;
  try {
    t$10 = yield doAwait(total(doubler));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$10 = -1;
  }
  console.log(`total ${t$10}`);
  /** @type {string} */
  let t$11;
  try {
    t$11 = yield doAwait(later("later"));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$11 = "?";
  }
  console.log(t$11);
  console.log(`calls ${doubler.calls}`);
  /** @type {string} */
  let t$12;
  try {
    t$12 = yield doAwait(explain(doubler.ask(4)));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$12 = "?";
  }
  console.log(t$12);
  /** @type {string} */
  let t$13;
  try {
    t$13 = yield doAwait(explain(deep(doubler)));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$13 = "?";
  }
  console.log(t$13);
  /** @type {string} */
  let t$14;
  try {
    t$14 = yield doAwait(explain(halved(-5)));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$14 = "?";
  }
  console.log(t$14);
  /** @type {string} */
  let t$15;
  try {
    t$15 = yield doAwait(explain(broken()));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$15 = "?";
  }
  console.log(t$15);
  /** @type {string} */
  let t$16;
  try {
    t$16 = yield doAwait(explain(through()));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$16 = "?";
  }
  console.log(t$16);
  /** @type {number} */
  let t$17;
  try {
    t$17 = yield doAwait(found(doubler, 4));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$17 = 0;
  }
  console.log(`found ${t$17}`);
  /** @type {number} */
  let t$18;
  try {
    t$18 = yield doAwait(found(doubler, 5));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$18 = 0;
  }
  console.log(`found ${t$18}`);
  /** @type {readonly number[]} */
  let t$19;
  try {
    t$19 = sure(2);
  } catch (e$) {
    if (!(e$ instanceof Negative)) throw e$;
    t$19 = Object.freeze([]);
  }
  const t$21 = t$19.length;
  /** @type {readonly number[]} */
  let t$20;
  try {
    t$20 = sure(-2);
  } catch (e$) {
    if (!(e$ instanceof Negative)) throw e$;
    t$20 = Object.freeze([]);
  }
  console.log(`sure ${t$21} ${t$20.length}`);
}

runAsync(adaptAwaiter(fn));
