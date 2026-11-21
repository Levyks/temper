import {
  PromiseBuilder,
  adaptAwaiter,
  finishAsyncWork,
  runAsync,
} from "@temperlang/core";
import { Test } from "@temperlang/std/testing";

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
