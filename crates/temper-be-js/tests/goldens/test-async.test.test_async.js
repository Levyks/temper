import {
  PromiseBuilder,
  adaptAwaiter,
  finishAsyncWork,
  runAsync,
} from "@temperlang/core";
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

it("an async block", async function () {
  const test = new Test();
  try {
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn(doAwait) {
      test.assert(((1 + 1) | 0) === 2, () => "not shown");
    }
    runAsync(adaptAwaiter(fn));
  } finally {
    await finishAsyncWork();
    test.softFailToHard();
  }
});

it("a later turn", async function () {
  const test = new Test();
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
      } catch {
        n = -1;
      }
      test.assert(n === 1, () => `later turn got ${n}`);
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
  } finally {
    await finishAsyncWork();
    test.softFailToHard();
  }
});

it("awaits", async function () {
  const test = new Test();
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
        } catch {
          r = 5;
        }
        {
          const actual = r;
          const expected = 5;
          test.assert(actual === expected, () => `expected r == (${expected}) not (${actual})`);
        }
        t.endAwaiting(false);
      } catch {
        t.endAwaiting(true);
      }
    }
    runAsync(adaptAwaiter(fn));
  } finally {
    await finishAsyncWork();
    test.softFailToHard();
  }
});

it("returns after an await", async function () {
  const t = new Test();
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
          t2.endAwaiting(false);
          return;
        }
        t.assert(false, () => "unreached");
        t2.endAwaiting(false);
      } catch {
        t2.endAwaiting(true);
      }
    }
    runAsync(adaptAwaiter(fn));
  } finally {
    await finishAsyncWork();
    t.softFailToHard();
  }
});

it("awaits in a loop", async function () {
  const test = new Test();
  try {
    const t = test;
    t.beginAwaiting();
    /**
     * @param {(p: Promise<unknown>) => void} doAwait
     * @returns {Generator<any>}
     */
    function* fn(doAwait) {
      try {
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
          } catch {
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
        t.endAwaiting(false);
      } catch {
        t.endAwaiting(true);
      }
    }
    runAsync(adaptAwaiter(fn));
  } finally {
    await finishAsyncWork();
    test.softFailToHard();
  }
});
