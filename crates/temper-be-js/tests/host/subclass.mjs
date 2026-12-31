// Host code implementing the generated `classes` package's interfaces, for
// `functional.rs`'s `runs`. `Shape` has an abstract property, `area`, and a
// default method, `describe`; `Limited`, abstract methods. A class extends
// `type(I)`, as generated classes do, which TypeScript checks with
// `@implements`; or `I` itself, which TypeScript rejects, as the interface
// declares its members as fields, but which works. A field of the class's
// own is kept, and `instanceof` knows both. tsc checks the first kind,
// strict, with the generated code.

import { type } from "@temperlang/core";
import { Limited, Shape } from "./classes/classes.js";

/** @implements {Shape} */
class Square extends type(Shape) {
  /** @type {number} */
  #side;

  /** @param {number} side */
  constructor(side) {
    super();
    this.#side = side;
  }

  get area() {
    return this.#side ** 2;
  }

  /** @returns {string} */
  describe() {
    return `square of area ${this.area}`;
  }
}
const square = new Square(3);
console.log(`type(I) ${square.describe()} ${square instanceof Shape}`);

class Direct extends Shape {
  #side = 2;
  // @ts-expect-error: `area` is a field to TypeScript.
  get area() {
    return this.#side ** 2;
  }
}
const direct = new Direct();
console.log(`I ${direct.describe()} ${direct instanceof Shape}`);

class Sized extends Shape {
  area = 5;
}
console.log(`I's field ${new Sized().describe()}`);

class Steps extends Limited {
  // @ts-expect-error: `next` is a field to TypeScript.
  next(n) {
    return n + 1;
  }
  // @ts-expect-error: So is `tooFar`.
  tooFar() {
    return 9;
  }
}
const steps = new Steps();
console.log(`I's methods ${steps.next(1)} ${steps.tooFar()} ${steps instanceof Limited}`);
