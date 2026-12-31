import { PromiseBuilder, adaptAwaiter, runAsync } from "@temperlang/core";
import {
  CancelSource,
  CancelToken,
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
  } catch {
    return "stops";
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
  } catch {
    t$0 = -1;
  }
  console.log(`quick ${t$0}`);
  /** @type {number} */
  let t$1;
  try {
    t$1 = yield doAwait(cancellable(stuck.promise, token));
  } catch {
    t$1 = -1;
  }
  console.log(`stuck ${t$1}`);
  /** @type {number} */
  let t$2;
  try {
    t$2 = yield doAwait(cancellable(slow.promise, token));
  } catch {
    t$2 = -1;
  }
  console.log(`slow ${t$2}`);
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
  } catch {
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
