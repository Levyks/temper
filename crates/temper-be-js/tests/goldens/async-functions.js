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
  withCause,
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
 * @param {Source} source
 * @param {Port} port
 * @returns {Promise<string>}
 */
function sorted(source, port) {
  /** @type {import("@temperlang/core/async.js").PromiseBuilder<string>} */
  const done = new PromiseBuilder();
  /**
   * @param {(p: Promise<unknown>) => void} doAwait
   * @returns {Generator<any>}
   */
  function* fn(doAwait) {
    try {
      /** @type {string} */
      let t$1;
      {
        const first = yield doAwait(port.ask(1));
        /** @type {string} */
        let t$3;
        if (source instanceof Fixed) {
          /** @type {string} */
          let t$2;
          {
            const n = /** @type {Fixed} */ (/** @type {unknown} */ (source)).n;
            if (n > first) {
              done.complete("high");
              return;
            }
            t$2 = `low ${n}`;
          }
          t$3 = t$2;
        } else {
          t$3 = source instanceof Asked ? `half ${half(/** @type {Asked} */ (/** @type {unknown} */ (source)).n)}` : panic();
        }
        t$1 = t$3;
      }
      const value = t$1;
      done.complete(value);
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
 * @returns {number}
 * @throws {AskError}
 */
function any(n) {
  if (n > 90) {
    throw new Negative(n);
  }
  return n;
}

/**
 * @param {Port} port
 * @param {number} n
 * @returns {Promise<number | null>}
 */
function noted(port, n) {
  /** @type {import("@temperlang/core/async.js").PromiseBuilder<number | null>} */
  const done = new PromiseBuilder();
  /**
   * @param {(p: Promise<unknown>) => void} doAwait
   * @returns {Generator<any>}
   */
  function* fn(doAwait) {
    try {
      /** @type {number | null} */
      let t$4;
      {
        /** @type {number} */
        let t$5;
        try {
          t$5 = yield doAwait(port.ask(n));
        } catch (e) {
          if (!(e instanceof BrokenPromise)) throw e;
          console.log("noted");
          throw withCause(new Negative(-2), e);
        }
        const got = t$5;
        t$4 = got;
      }
      const value = t$4;
      done.complete(value);
    } catch (e2) {
      if (!(e2 instanceof Negative)) throw e2;
      done.breakWith(e2);
    }
  }
  runAsync(adaptAwaiter(fn));
  return done.promise;
}

/**
 * @param {number} limit
 * @returns {number}
 */
function firstOver(limit) {
  let i = 1;
  while (true) {
    if (i > limit) {
      return i;
    }
    i = Math.imul(i, 2);
  }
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
      let t$6;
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
        t$6 = sum;
      }
      const value = t$6;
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

/**
 * @param {Port} port
 * @param {number} n
 * @returns {Promise<string>}
 */
function tried(port, n) {
  /** @type {import("@temperlang/core/async.js").PromiseBuilder<string>} */
  const done = new PromiseBuilder();
  /**
   * @param {(p: Promise<unknown>) => void} doAwait
   * @returns {Generator<any>}
   */
  function* fn(doAwait) {
    try {
      /** @type {string} */
      let t$7;
      {
        /** @type {number} */
        let got;
        /** @type {BrokenPromise | null} */
        let caught = null;
        /** @type {number | null} */
        let held = null;
        try {
          held = yield doAwait(port.ask(n));
        } catch (failure) {
          if (!(failure instanceof BrokenPromise)) throw failure;
          caught = failure;
        }
        if (held == null) {
          const e = /** @type {BrokenPromise} */ (caught);
          done.complete(`no: ${why(e)}`);
          return;
        } else {
          got = held;
        }
        /** @type {number} */
        let part;
        /** @type {Negative | null} */
        let caught2 = null;
        /** @type {number | null} */
        let held2 = null;
        try {
          held2 = half((got - 8) | 0);
        } catch (failure2) {
          if (!(failure2 instanceof Negative)) throw failure2;
          caught2 = failure2;
        }
        if (held2 == null) {
          const e = /** @type {Negative} */ (caught2);
          done.complete(`low ${e.n}`);
          return;
        } else {
          part = held2;
        }
        /** @type {number} */
        let more;
        try {
          more = half(part);
        } catch (e2) {
          if (!(e2 instanceof Negative)) throw e2;
          console.log(`less ${e2.n}`);
          throw e2;
        }
        if (more > 9) {
          done.complete("more");
          return;
        }
        t$7 = `gave ${part}`;
      }
      const value = t$7;
      done.complete(value);
    } catch (e3) {
      if (!(e3 instanceof Negative)) throw e3;
      done.breakWith(e3);
    }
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
        let t$8;
        {
          self.#calls = (self.#calls + 1) | 0;
          if (n < 0) {
            throw new Negative(n);
          }
          t$8 = Math.imul(n, 2);
        }
        const value = t$8;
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

export class Gauge extends type() {
  /** @type {number} */
  #level;

  /** @param {number} level */
  constructor(level) {
    super();
    this.#level = level;
  }

  /** @returns {number} */
  get level() {
    return this.#level;
  }

  /** @param {number} value */
  set level(value) {
    this.#level = value;
  }

  /**
   * @param {Port} port
   * @param {number} n
   * @returns {Promise<number>}
   */
  fill(port, n) {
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
        let t$9;
        {
          self.#level = yield doAwait(port.ask(n));
          t$9 = self.#level;
        }
        const value = t$9;
        done.complete(value);
      } catch (e) {
        if (!(e instanceof BrokenPromise)) throw e;
        done.breakWith(/** @type {Error} */ (/** @type {unknown} */ (e)));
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

export class Checker extends type() {
  /** @type {Port} */
  #port;
  /** @type {number | null} */
  #limit;

  /** @param {Port} port */
  constructor(port) {
    super();
    this.#port = port;
    this.#limit = 50;
  }

  /** @returns {number | null} */
  get limit() {
    return this.#limit;
  }

  /** @param {number | null} value */
  set limit(value) {
    this.#limit = value;
  }

  /**
   * @param {number} n
   * @returns {boolean}
   */
  within(n) {
    if (n >= 0) {
      return (this.#limit ?? 0) !== n;
    } else {
      return false;
    }
  }

  /**
   * @param {number} n
   * @returns {Promise<number>}
   */
  check(n) {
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
        let t$10;
        {
          const m = any(n);
          if (!self.within(m)) {
            throw new Negative(0);
          }
          /** @type {number} */
          let got;
          try {
            got = yield doAwait(self.#port.ask(m));
          } catch (e) {
            if (!(e instanceof BrokenPromise)) throw e;
            throw withCause(new Negative(-1), e);
          }
          t$10 = got;
        }
        const value = t$10;
        done.complete(value);
      } catch (e2) {
        if (!(e2 instanceof AskError)) throw e2;
        done.breakWith(e2);
      }
    }
    runAsync(adaptAwaiter(fn));
    return done.promise;
  }
}

const doubler = new Doubler();

/**
 * @param {(p: Promise<unknown>) => void} doAwait
 * @returns {Generator<any>}
 */
function* fn(doAwait) {
  /** @type {number} */
  let t$11;
  try {
    t$11 = yield doAwait(askTwice(doubler, 3));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$11 = -1;
  }
  console.log(`twice ${t$11}`);
  /** @type {number} */
  let t$12;
  try {
    t$12 = yield doAwait(askTwice(doubler, -3));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$12 = -1;
  }
  console.log(`fails ${t$12}`);
  /** @type {string} */
  let t$13;
  try {
    t$13 = yield doAwait(describe(doubler, 0));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$13 = "?";
  }
  console.log(t$13);
  /** @type {string} */
  let t$14;
  try {
    t$14 = yield doAwait(describe(doubler, 1));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$14 = "?";
  }
  console.log(t$14);
  /** @type {string} */
  let t$15;
  try {
    t$15 = yield doAwait(describe(doubler, -1));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$15 = "?";
  }
  console.log(t$15);
  /** @type {number} */
  let t$16;
  try {
    t$16 = yield doAwait(read(new Asked(5), doubler));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$16 = -1;
  }
  console.log(`asked ${t$16}`);
  /** @type {number} */
  let t$17;
  try {
    t$17 = yield doAwait(read(new Fixed(5), doubler));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$17 = -1;
  }
  console.log(`fixed ${t$17}`);
  /** @type {number} */
  let t$18;
  try {
    t$18 = yield doAwait(total(doubler));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$18 = -1;
  }
  console.log(`total ${t$18}`);
  /** @type {string} */
  let t$19;
  try {
    t$19 = yield doAwait(later("later"));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$19 = "?";
  }
  console.log(t$19);
  console.log(`calls ${doubler.calls}`);
  /** @type {string} */
  let t$20;
  try {
    t$20 = yield doAwait(explain(doubler.ask(4)));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$20 = "?";
  }
  console.log(t$20);
  /** @type {string} */
  let t$21;
  try {
    t$21 = yield doAwait(explain(deep(doubler)));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$21 = "?";
  }
  console.log(t$21);
  /** @type {string} */
  let t$22;
  try {
    t$22 = yield doAwait(explain(halved(-5)));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$22 = "?";
  }
  console.log(t$22);
  /** @type {string} */
  let t$23;
  try {
    t$23 = yield doAwait(explain(broken()));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$23 = "?";
  }
  console.log(t$23);
  /** @type {string} */
  let t$24;
  try {
    t$24 = yield doAwait(explain(through()));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$24 = "?";
  }
  console.log(t$24);
  /** @type {number} */
  let t$25;
  try {
    t$25 = yield doAwait(found(doubler, 4));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$25 = 0;
  }
  console.log(`found ${t$25}`);
  /** @type {number} */
  let t$26;
  try {
    t$26 = yield doAwait(found(doubler, 5));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$26 = 0;
  }
  console.log(`found ${t$26}`);
  /** @type {string} */
  let t$27;
  try {
    t$27 = yield doAwait(sorted(new Fixed(9), doubler));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$27 = "?";
  }
  console.log(t$27);
  /** @type {string} */
  let t$28;
  try {
    t$28 = yield doAwait(sorted(new Fixed(1), doubler));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$28 = "?";
  }
  console.log(t$28);
  /** @type {string} */
  let t$29;
  try {
    t$29 = yield doAwait(sorted(new Asked(3), doubler));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$29 = "?";
  }
  console.log(t$29);
  /** @type {string} */
  let t$30;
  try {
    t$30 = yield doAwait(sorted(new Asked(-3), doubler));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$30 = "?";
  }
  console.log(t$30);
  const checker = new Checker(doubler);
  /** @type {string} */
  let t$31;
  try {
    t$31 = yield doAwait(explain(checker.check(4)));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$31 = "?";
  }
  console.log(t$31);
  /** @type {string} */
  let t$32;
  try {
    t$32 = yield doAwait(explain(checker.check(50)));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$32 = "?";
  }
  console.log(t$32);
  /** @type {string} */
  let t$33;
  try {
    t$33 = yield doAwait(explain(checker.check(99)));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$33 = "?";
  }
  console.log(t$33);
  /** @type {string} */
  let t$34;
  try {
    t$34 = yield doAwait(tried(doubler, 5));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$34 = "?";
  }
  console.log(t$34);
  /** @type {string} */
  let t$35;
  try {
    t$35 = yield doAwait(tried(doubler, 1));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$35 = "?";
  }
  console.log(t$35);
  /** @type {string} */
  let t$36;
  try {
    t$36 = yield doAwait(tried(doubler, -1));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    t$36 = "?";
  }
  console.log(t$36);
  /** @type {number | null} */
  let kept;
  try {
    kept = yield doAwait(noted(doubler, 3));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    kept = null;
  }
  /** @type {number | null} */
  let lost;
  try {
    lost = yield doAwait(noted(doubler, -3));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    lost = null;
  }
  console.log(`${kept == null ? 0 : kept} ${lost == null ? 0 : lost}`);
  console.log(`over ${firstOver(20)}`);
  /** @type {readonly number[]} */
  let t$37;
  try {
    t$37 = sure(2);
  } catch (e$) {
    if (!(e$ instanceof Negative)) throw e$;
    t$37 = Object.freeze([]);
  }
  const t$39 = t$37.length;
  /** @type {readonly number[]} */
  let t$38;
  try {
    t$38 = sure(-2);
  } catch (e$) {
    if (!(e$ instanceof Negative)) throw e$;
    t$38 = Object.freeze([]);
  }
  console.log(`sure ${t$39} ${t$38.length}`);
  const gauge = new Gauge(0);
  /** @type {number} */
  let filled;
  try {
    filled = yield doAwait(gauge.fill(doubler, 6));
  } catch (e$) {
    if (!(e$ instanceof BrokenPromise)) throw e$;
    filled = 0;
  }
  console.log(`gauge ${gauge.level} ${filled}`);
}

runAsync(adaptAwaiter(fn));
