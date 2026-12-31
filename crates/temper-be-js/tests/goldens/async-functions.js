import {
  PromiseBuilder,
  adaptAwaiter,
  bubble,
  panic,
  runAsync,
  type,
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
    } catch {
      done.breakPromise();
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
    try {
      if (n === 0) {
        done.complete("zero");
        return;
      }
      /** @type {number} */
      let r;
      try {
        r = yield doAwait(port.ask(n));
      } catch {
        r = -1;
      }
      if (r < 0) {
        done.complete("failed");
        return;
      } else {
        done.complete(`got ${r}`);
        return;
      }
    } catch {
      done.breakPromise();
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
    } catch {
      done.breakPromise();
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
    } catch {
      done.breakPromise();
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
    /** @type {void} */
    let t$2;
    {
      const value = x;
      t$2 = done.complete(value);
    }
    t$2;
  }
  runAsync(adaptAwaiter(fn));
  return done.promise;
}

export class Port extends type() {
  /** @type {(n: number) => Promise<number>} */
  ask = /** @type {any} */ (undefined);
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
        let t$3;
        {
          self.#calls = (self.#calls + 1) | 0;
          if (n < 0) {
            bubble();
          }
          t$3 = Math.imul(n, 2);
        }
        const value = t$3;
        done.complete(value);
      } catch {
        done.breakPromise();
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
  let t$4;
  try {
    t$4 = yield doAwait(askTwice(doubler, 3));
  } catch {
    t$4 = -1;
  }
  console.log(`twice ${t$4}`);
  /** @type {number} */
  let t$5;
  try {
    t$5 = yield doAwait(askTwice(doubler, -3));
  } catch {
    t$5 = -1;
  }
  console.log(`fails ${t$5}`);
  /** @type {string} */
  let t$6;
  try {
    t$6 = yield doAwait(describe(doubler, 0));
  } catch {
    t$6 = "?";
  }
  console.log(t$6);
  /** @type {string} */
  let t$7;
  try {
    t$7 = yield doAwait(describe(doubler, 1));
  } catch {
    t$7 = "?";
  }
  console.log(t$7);
  /** @type {string} */
  let t$8;
  try {
    t$8 = yield doAwait(describe(doubler, -1));
  } catch {
    t$8 = "?";
  }
  console.log(t$8);
  /** @type {number} */
  let t$9;
  try {
    t$9 = yield doAwait(read(new Asked(5), doubler));
  } catch {
    t$9 = -1;
  }
  console.log(`asked ${t$9}`);
  /** @type {number} */
  let t$10;
  try {
    t$10 = yield doAwait(read(new Fixed(5), doubler));
  } catch {
    t$10 = -1;
  }
  console.log(`fixed ${t$10}`);
  /** @type {number} */
  let t$11;
  try {
    t$11 = yield doAwait(total(doubler));
  } catch {
    t$11 = -1;
  }
  console.log(`total ${t$11}`);
  /** @type {string} */
  let t$12;
  try {
    t$12 = yield doAwait(later("later"));
  } catch {
    t$12 = "?";
  }
  console.log(t$12);
  console.log(`calls ${doubler.calls}`);
}

runAsync(adaptAwaiter(fn));
