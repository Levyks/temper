import { dropDeclaredFields, panic, type } from "@temperlang/core";

/**
 * @param {number} n
 * @returns {Shape}
 */
function shapeOf(n) {
  if (n > 1) {
    return new Line(n);
  } else {
    return new Dot(n);
  }
}

/**
 * @param {Shape} s
 * @returns {string}
 */
function named(s) {
  const name = s instanceof Dot ? "dot" : s instanceof Line ? "line" : panic();
  return name;
}

/**
 * @param {Shape} s
 * @param {Shape} t
 * @returns {string}
 */
function pair(s, t) {
  if (s instanceof Dot) {
    if (t instanceof Dot) {
      return "dd";
    } else if (t instanceof Line) {
      return "dl";
    } else {
      panic();
    }
  } else if (s instanceof Line) {
    return "l";
  } else {
    panic();
  }
}

/**
 * @param {number} n
 * @returns {number}
 */
function doubled(n) {
  return Math.imul(n, 2);
}

/**
 * @param {Shape} s
 * @param {boolean} early
 * @returns {number}
 */
function code(s, early) {
  if (early) {
    return s instanceof Dot ? 1 : s instanceof Line ? 2 : panic();
  }
  if (s.size > 1) {
    if (s instanceof Dot) {
      return 10;
    } else if (s instanceof Line) {
      return 20;
    } else {
      panic();
    }
  } else {
    return doubled(s instanceof Dot ? 3 : s instanceof Line ? 4 : panic());
  }
}

/**
 * @param {Body | null} b
 * @returns {string}
 */
function kind(b) {
  if (b == null) {
    return "none";
  } else if (b instanceof Sheet || b instanceof Wire) {
    return "thin";
  } else if (b instanceof Cube) {
    return "cube";
  } else if (b instanceof Ball) {
    return "ball";
  } else {
    panic();
  }
}

/**
 * @param {Outcome<number>} o
 * @returns {string}
 */
function told(o) {
  if (o instanceof Done) {
    return `done ${/** @type {Done<number>} */ (/** @type {unknown} */ (o)).value}`;
  } else if (o instanceof Failed) {
    return /** @type {Failed<number>} */ (/** @type {unknown} */ (o)).why;
  } else {
    panic();
  }
}

class Shape extends type() {
  /** @type {number} */
  size = /** @type {any} */ (undefined);

  constructor() {
    super();
    dropDeclaredFields(this);
  }
}

class Dot extends type(Shape) {
  /** @type {number} */
  #size;

  /** @param {number} size */
  constructor(size) {
    super();
    this.#size = size;
  }

  /** @returns {number} */
  get size() {
    return this.#size;
  }
}

class Line extends type(Shape) {
  /** @type {number} */
  #size;

  /** @param {number} size */
  constructor(size) {
    super();
    this.#size = size;
  }

  /** @returns {number} */
  get size() {
    return this.#size;
  }
}

class Namer extends type() {
  /**
   * @param {Shape} s
   * @returns {string}
   */
  name(s) {
    if (s instanceof Dot) {
      return "a dot";
    } else if (s instanceof Line) {
      return "a line";
    } else {
      panic();
    }
  }
}

class Body extends type() {}

class Sheet extends type(Body) {}

class Wire extends type(Body) {}

class Solid extends type(Body) {}

class Cube extends type(Solid) {}

class Ball extends type(Solid) {}

/** @template T */
class Outcome extends type() {}

/** @template T */
class Done extends type(Outcome) {
  /** @type {T} */
  #value;

  /** @param {T} value */
  constructor(value) {
    super();
    this.#value = value;
  }

  /** @returns {T} */
  get value() {
    return this.#value;
  }
}

/** @template T */
class Failed extends type(Outcome) {
  /** @type {string} */
  #why;

  /** @param {string} why */
  constructor(why) {
    super();
    this.#why = why;
  }

  /** @returns {string} */
  get why() {
    return this.#why;
  }
}

const dot = shapeOf(1);
const line = shapeOf(2);
console.log(`${named(dot)} ${named(line)} ${pair(dot, line)} ${pair(line, dot)}`);
console.log(`${code(line, true)} ${code(dot, false)} ${code(line, false)} ${new Namer().name(line)}`);
console.log(`${kind(null)} ${kind(new Wire())} ${kind(new Cube())} ${kind(new Ball())}`);
console.log(`${told(new Done(7))}, ${told(new Failed("failed"))}`);
