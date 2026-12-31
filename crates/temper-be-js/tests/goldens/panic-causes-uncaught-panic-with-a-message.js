import { namedErrors, panic } from "@temperlang/core";

/**
 * @param {number} n
 * @returns {number}
 * @throws {NotPositive}
 */
function positive(n) {
  if (n <= 0) {
    throw new NotPositive(n);
  }
  return n;
}

/**
 * @param {string} why
 * @returns {number}
 */
function stop(why) {
  panic(`stopped: ${why}`);
}

class Problem extends Error {}

namedErrors(Problem);

class NotPositive extends Problem {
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
    return `not positive (n: ${this.#n})`;
  }
}

console.log("before");
/** @type {number} */
let t$0;
try {
  t$0 = positive(3);
} catch (e$) {
  if (!(e$ instanceof NotPositive)) throw e$;
  t$0 = 0;
}
console.log(`after ${stop(`${t$0} reasons`)}`);
