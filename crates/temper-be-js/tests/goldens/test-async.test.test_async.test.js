import {
  BrokenPromise,
  CoreError,
  PromiseBuilder,
  adaptAwaiter,
  endTest,
  listedGet,
  namedErrors,
  panic,
  runAsync,
} from "@temperlang/core";
import { it } from "node:test";
import { Test } from "@temperlang/std/testing";

/**
 * @param {number} n
 * @returns {Promise<number>}
 */
function soon(n) {
  /** @type {import("@temperlang/core/async.js").PromiseBuilder<number>} */
  const pb = new PromiseBuilder();
  /**
   * @param {(p: Promise<unknown>) => void} doAwait
   * @returns {Generator<any>}
   */
  function* fn(doAwait) {
    pb.complete(n);
  }
  runAsync(adaptAwaiter(fn));
  return pb.promise;
}

/** @returns {Promise<number>} */
function broken() {
  /** @type {import("@temperlang/core/async.js").PromiseBuilder<number>} */
  const pb = new PromiseBuilder();
  pb.breakPromise();
  return pb.promise;
}

/**
 * @param {number} port
 * @returns {number}
 * @throws {PortClosed}
 */
function open(port) {
  throw new PortClosed(port);
}

class PortError extends Error {}

namedErrors(PortError);

class PortClosed extends PortError {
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
    return `port closed (port: ${this.#port})`;
  }
}

it("fails in an async block", async function () {
  const test = new Test();
  let failure;
  try {
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn(doAwait) {
      test.assert(((1 + 1) | 0) === 3, () => "failed in async");
    }
    runAsync(adaptAwaiter(fn));
  } catch (e) {
    failure = e;
    throw e;
  } finally {
    await endTest(test, failure);
  }
});

it("passes in an async block", async function () {
  const test = new Test();
  let failure;
  try {
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn(doAwait) {
      test.assert(((1 + 1) | 0) === 2, () => "not shown");
    }
    runAsync(adaptAwaiter(fn));
  } catch (e) {
    failure = e;
    throw e;
  } finally {
    await endTest(test, failure);
  }
});

it("fails in a later turn", async function () {
  const test = new Test();
  let failure;
  try {
    /** @type {import("@temperlang/core/async.js").PromiseBuilder<number>} */
    const pb = new PromiseBuilder();
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn(doAwait) {
      /** @type {number} */
      let n;
      try {
        n = yield doAwait(pb.promise);
      } catch (e$) {
        if (!(e$ instanceof BrokenPromise)) throw e$;
        n = -1;
      }
      test.assert(n === 2, () => `later turn got ${n}`);
    }
    runAsync(adaptAwaiter(fn));
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn3(doAwait) {
      pb.complete(1);
    }
    runAsync(adaptAwaiter(fn3));
  } catch (e) {
    failure = e;
    throw e;
  } finally {
    await endTest(test, failure);
  }
});

it("passes after a later turn", async function () {
  const test = new Test();
  let failure;
  try {
    const actual = (1 + 1) | 0;
    const expected = 2;
    test.assert(actual === expected, () => `expected 1 + 1 == (${expected}) not (${actual})`);
  } catch (e) {
    failure = e;
    throw e;
  } finally {
    await endTest(test, failure);
  }
});

it("fails hard in an async block", async function () {
  const test = new Test();
  let failure;
  try {
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn(doAwait) {
      test.fail("failed hard in async");
    }
    runAsync(adaptAwaiter(fn));
  } catch (e) {
    failure = e;
    throw e;
  } finally {
    await endTest(test, failure);
  }
});

it("dies in an async block", async function () {
  const test = new Test();
  let failure;
  try {
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn(doAwait) {
      panic();
    }
    runAsync(adaptAwaiter(fn));
  } catch (e) {
    failure = e;
    throw e;
  } finally {
    await endTest(test, failure);
  }
});

it("passes after", async function () {
  const test = new Test();
  let failure;
  try {
    const actual = (1 + 1) | 0;
    const expected = 2;
    test.assert(actual === expected, () => `expected 1 + 1 == (${expected}) not (${actual})`);
  } catch (e) {
    failure = e;
    throw e;
  } finally {
    await endTest(test, failure);
  }
});

it("waits on nothing", async function () {
  const test = new Test();
  let failure;
  try {
    /** @type {import("@temperlang/core/async.js").PromiseBuilder<number>} */
    const never = new PromiseBuilder();
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn(doAwait) {
      /** @type {number} */
      let n;
      try {
        n = yield doAwait(never.promise);
      } catch (e$) {
        if (!(e$ instanceof BrokenPromise)) throw e$;
        n = -1;
      }
      test.assert(false, () => `ran ${n}`);
    }
    runAsync(adaptAwaiter(fn));
  } catch (e) {
    failure = e;
    throw e;
  } finally {
    await endTest(test, failure);
  }
});

it("own failure wins", async function () {
  const test = new Test();
  let failure;
  try {
    test.assert(false, () => "soft failure");
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn2(doAwait) {
      test.fail("async failure");
    }
    runAsync(adaptAwaiter(fn2));
    /** @type {readonly number[]} */
    const ls = Object.freeze([1]);
    const actual = listedGet(/** @type {number[]} */ (ls), 5);
    const expected = 1;
    test.assert(actual === expected, () => `expected ls[5] == (${expected}) not (${actual})`);
  } catch (e) {
    failure = e;
    throw e;
  } finally {
    await endTest(test, failure);
  }
});

it("awaits", async function () {
  const test = new Test();
  let failure;
  try {
    const t = test;
    t.beginAwaiting();
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn(doAwait) {
      try {
        const n = yield doAwait(soon(1));
        {
          const actual = n;
          const expected = 1;
          test.assert(actual === expected, () => `expected n == (${expected}) not (${actual})`);
        }
        if ((yield doAwait(soon(n))) === 1) {
          const actual = yield doAwait(soon(2));
          const expected = 2;
          test.assert(actual === expected, () => `expected await soon(2) == (${expected}) not (${actual})`);
        } else {
          test.assert(false, () => "expected false");
        }
        /** @type {number} */
        let r;
        try {
          r = yield doAwait(broken());
        } catch (e$) {
          if (!(e$ instanceof BrokenPromise)) throw e$;
          r = 5;
        }
        {
          const actual = r;
          const expected = 5;
          test.assert(actual === expected, () => `expected r == (${expected}) not (${actual})`);
        }
        t.endAwaiting(null);
      } catch (e) {
        if (!(e instanceof BrokenPromise)) throw e;
        t.endAwaiting(/** @type {Error} */ (/** @type {unknown} */ (e)).message);
      }
    }
    runAsync(adaptAwaiter(fn));
  } catch (e) {
    failure = e;
    throw e;
  } finally {
    await endTest(test, failure);
  }
});

it("returns after an await", async function () {
  const t = new Test();
  let failure;
  try {
    const t2 = t;
    t2.beginAwaiting();
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn(doAwait) {
      try {
        if ((yield doAwait(soon(1))) === 1) {
          t2.endAwaiting(null);
          return;
        }
        t.assert(false, () => "unreached");
        t2.endAwaiting(null);
      } catch (e) {
        if (!(e instanceof BrokenPromise)) throw e;
        t2.endAwaiting(/** @type {Error} */ (/** @type {unknown} */ (e)).message);
      }
    }
    runAsync(adaptAwaiter(fn));
  } catch (e) {
    failure = e;
    throw e;
  } finally {
    await endTest(t, failure);
  }
});

it("returns in a handler", async function () {
  const test = new Test();
  let failure;
  try {
    const t = test;
    t.beginAwaiting();
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn(doAwait) {
      /** @type {number} */
      let n;
      /** @type {number | null} */
      let held = null;
      try {
        held = yield doAwait(soon(1));
      } catch (e$) {
        if (!(e$ instanceof BrokenPromise)) throw e$;
      }
      if (held == null) {
        t.endAwaiting(null);
        return;
      } else {
        n = held;
      }
      /** @type {number} */
      let m;
      /** @type {number | null} */
      let held2 = null;
      try {
        held2 = yield doAwait(broken());
      } catch (e$) {
        if (!(e$ instanceof BrokenPromise)) throw e$;
      }
      if (held2 == null) {
        t.endAwaiting(null);
        return;
      } else {
        m = held2;
      }
      test.assert(false, () => `went on ${n} ${m}`);
      t.endAwaiting(null);
    }
    runAsync(adaptAwaiter(fn));
  } catch (e) {
    failure = e;
    throw e;
  } finally {
    await endTest(test, failure);
  }
});

it("awaits in a loop", async function () {
  const test = new Test();
  let failure;
  try {
    const t = test;
    t.beginAwaiting();
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn(doAwait) {
      let sum = 0;
      let i = 0;
      while (i < 4) {
        if (i === 1) {
          i = (i + 1) | 0;
          continue;
        }
        if (i === 3) {
          break;
        }
        /** @type {number} */
        let k;
        try {
          k = yield doAwait(soon(i));
        } catch (e$) {
          if (!(e$ instanceof BrokenPromise)) throw e$;
          k = -1;
        }
        {
          const actual = k;
          const expected = i;
          test.assert(actual === expected, () => `expected k == (${expected}) not (${actual})`);
        }
        sum = (sum + k) | 0;
        i = (i + 1) | 0;
      }
      {
        const actual = sum;
        const expected = 2;
        test.assert(actual === expected, () => `expected sum == (${expected}) not (${actual})`);
      }
      t.endAwaiting(null);
    }
    runAsync(adaptAwaiter(fn));
  } catch (e) {
    failure = e;
    throw e;
  } finally {
    await endTest(test, failure);
  }
});

it("fails after an await", async function () {
  const test = new Test();
  let failure;
  try {
    const t = test;
    t.beginAwaiting();
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn(doAwait) {
      try {
        const n = yield doAwait(soon(1));
        test.assert(n === 2, () => `own await got ${n}`);
        t.endAwaiting(null);
      } catch (e) {
        if (!(e instanceof BrokenPromise)) throw e;
        t.endAwaiting(/** @type {Error} */ (/** @type {unknown} */ (e)).message);
      }
    }
    runAsync(adaptAwaiter(fn));
  } catch (e) {
    failure = e;
    throw e;
  } finally {
    await endTest(test, failure);
  }
});

it("fails hard after an await", async function () {
  const test = new Test();
  let failure;
  try {
    const t = test;
    t.beginAwaiting();
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn(doAwait) {
      try {
        const n = yield doAwait(soon(1));
        test.assertHard(n === 2, () => `own hard got ${n}`);
        test.assert(false, () => "went on");
        t.endAwaiting(null);
      } catch (e) {
        if (!(e instanceof BrokenPromise)) throw e;
        t.endAwaiting(/** @type {Error} */ (/** @type {unknown} */ (e)).message);
      }
    }
    runAsync(adaptAwaiter(fn));
  } catch (e) {
    failure = e;
    throw e;
  } finally {
    await endTest(test, failure);
  }
});

it("awaits a broken promise", async function () {
  const test = new Test();
  let failure;
  try {
    const t = test;
    t.beginAwaiting();
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn(doAwait) {
      try {
        yield doAwait(broken());
        test.assert(false, () => "went on");
        t.endAwaiting(null);
      } catch (e) {
        if (!(e instanceof BrokenPromise)) throw e;
        t.endAwaiting(/** @type {Error} */ (/** @type {unknown} */ (e)).message);
      }
    }
    runAsync(adaptAwaiter(fn));
  } catch (e) {
    failure = e;
    throw e;
  } finally {
    await endTest(test, failure);
  }
});

it("throws after an await", async function () {
  const test = new Test();
  let failure;
  try {
    const t = test;
    t.beginAwaiting();
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn(doAwait) {
      try {
        const n = yield doAwait(soon(1));
        open(n);
        test.assert(false, () => "went on");
        t.endAwaiting(null);
      } catch (e) {
        if (!(e instanceof CoreError || e instanceof PortError)) throw e;
        t.endAwaiting(e.message);
      }
    }
    runAsync(adaptAwaiter(fn));
  } catch (e) {
    failure = e;
    throw e;
  } finally {
    await endTest(test, failure);
  }
});

it("never ends", async function () {
  const test = new Test();
  let failure;
  try {
    const t = test;
    t.beginAwaiting();
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn(doAwait) {
      try {
        yield doAwait(new PromiseBuilder().promise);
        test.assert(false, () => "went on");
        t.endAwaiting(null);
      } catch (e) {
        if (!(e instanceof BrokenPromise)) throw e;
        t.endAwaiting(/** @type {Error} */ (/** @type {unknown} */ (e)).message);
      }
    }
    runAsync(adaptAwaiter(fn));
  } catch (e) {
    failure = e;
    throw e;
  } finally {
    await endTest(test, failure);
  }
});
