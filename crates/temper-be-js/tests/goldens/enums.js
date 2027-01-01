import {
  listedGet,
  listedJoin,
  markAbstract,
  panic,
  type,
  unimplementedMethod,
} from "@temperlang/core";
import { LinkStep } from "./link.js";

/**
 * @param {Described} d
 * @returns {string}
 */
function say(d) {
  return d.describe();
}

/**
 * @param {LinkStep} a
 * @returns {string}
 */
function act(a) {
  if (a.eq(LinkStep.Wait) || a.eq(LinkStep.SendTest)) {
    return `keep ${a.name}`;
  } else if (a.eq(LinkStep.Close)) {
    return "close";
  } else {
    panic();
  }
}

/** @returns {string} */
function local() {
  return `${Side.Left.name} ${Side.Right.ordinal}`;
}

export class Described extends type() {
  /** @returns {string} */
  describe() {
    return unimplementedMethod("Described.describe");
  }
}

markAbstract(Described, "describe");
/** @type {Level} */
let Level$Low;
/** @type {Level} */
let Level$Middle;
/** @type {Level} */
let Level$High;

export class Level extends type(Described) {
  /** @returns {Level} */
  static get Low() {
    return Level$Low;
  }

  /** @returns {Level} */
  static get Middle() {
    return Level$Middle;
  }

  /** @returns {Level} */
  static get High() {
    return Level$High;
  }

  /** @type {number} */
  #ordinal;
  /** @type {string} */
  #name;

  /**
   * @param {number} ordinal
   * @param {string} name
   */
  constructor(ordinal, name) {
    super();
    this.#ordinal = ordinal;
    this.#name = name;
  }

  /** @returns {number} */
  get ordinal() {
    return this.#ordinal;
  }

  /** @returns {string} */
  get name() {
    return this.#name;
  }

  /**
   * @param {Level} other
   * @returns {boolean}
   */
  eq(other) {
    return this.#ordinal === other.#ordinal;
  }

  /** @returns {Level} */
  next() {
    const subject = this;
    if (subject.eq(Level.Low)) {
      return Level.Middle;
    } else {
      return Level.High;
    }
  }

  /** @returns {string} */
  describe() {
    return `level ${this.#name}`;
  }
}

/** @type {Word} */
let Word$None;
/** @type {Word} */
let Word$Default;
/** @type {Word} */
let Word$True;
/** @type {Word} */
let Word$Self;

class Word extends type() {
  /** @returns {Word} */
  static get None() {
    return Word$None;
  }

  /** @returns {Word} */
  static get Default() {
    return Word$Default;
  }

  /** @returns {Word} */
  static get True() {
    return Word$True;
  }

  /** @returns {Word} */
  static get Self() {
    return Word$Self;
  }

  /** @type {number} */
  #ordinal;
  /** @type {string} */
  #name;

  /**
   * @param {number} ordinal
   * @param {string} name
   */
  constructor(ordinal, name) {
    super();
    this.#ordinal = ordinal;
    this.#name = name;
  }

  /** @returns {number} */
  get ordinal() {
    return this.#ordinal;
  }

  /** @returns {string} */
  get name() {
    return this.#name;
  }

  /**
   * @param {Word} other
   * @returns {boolean}
   */
  eq(other) {
    return this.#ordinal === other.#ordinal;
  }
}

/** @type {Side} */
let Side$Left;
/** @type {Side} */
let Side$Right;

class Side extends type() {
  /** @returns {Side} */
  static get Left() {
    return Side$Left;
  }

  /** @returns {Side} */
  static get Right() {
    return Side$Right;
  }

  /** @type {number} */
  #ordinal;
  /** @type {string} */
  #name;

  /**
   * @param {number} ordinal
   * @param {string} name
   */
  constructor(ordinal, name) {
    super();
    this.#ordinal = ordinal;
    this.#name = name;
  }

  /** @returns {number} */
  get ordinal() {
    return this.#ordinal;
  }

  /** @returns {string} */
  get name() {
    return this.#name;
  }

  /**
   * @param {Side} other
   * @returns {boolean}
   */
  eq(other) {
    return this.#ordinal === other.#ordinal;
  }
}

/** @type {Gear} */
let Gear$Park;
/** @type {Gear} */
let Gear$Drive;

class Gear extends type() {
  /** @returns {Gear} */
  static get Park() {
    return Gear$Park;
  }

  /** @returns {Gear} */
  static get Drive() {
    return Gear$Drive;
  }

  /** @type {number} */
  #ordinal;
  /** @type {string} */
  #name;

  /**
   * @param {number} ordinal
   * @param {string} name
   */
  constructor(ordinal, name) {
    super();
    this.#ordinal = ordinal;
    this.#name = name;
  }

  /** @returns {number} */
  get ordinal() {
    return this.#ordinal;
  }

  /** @returns {string} */
  get name() {
    return this.#name;
  }

  /**
   * @param {Gear} other
   * @returns {boolean}
   */
  eq(other) {
    return this.#ordinal === other.#ordinal;
  }
}

Level$Low = new Level(0, "Low");
Level$Middle = new Level(1, "Middle");
Level$High = new Level(2, "High");
Word$None = new Word(0, "None");
Word$Default = new Word(1, "Default");
Word$True = new Word(2, "True");
Word$Self = new Word(3, "Self");
Side$Left = new Side(0, "Left");
Side$Right = new Side(1, "Right");
Gear$Park = new Gear(0, "Park");
Gear$Drive = new Gear(1, "Drive");
/** @type {readonly Level[]} */
const levels = Object.freeze([Level.High, Level.Low]);
console.log(listedJoin(/** @type {Level[]} */ (levels), " ", (l) => `${l.name}=${l.ordinal}`));
console.log(`${listedGet(/** @type {Level[]} */ (levels), 1).eq(Level.Low)} ${listedGet(/** @type {Level[]} */ (levels), 0).eq(Level.Low)} ${!listedGet(/** @type {Level[]} */ (levels), 0).eq(Level.Low)}`);
console.log(`${say(Level.Low)}, ${say(Level.Low.next())}, ${say(Level.Middle.next())}`);
console.log(`${act(LinkStep.SendTest)} ${act(LinkStep.Close)} ${LinkStep.Close.ends} ${LinkStep.Wait.ends}`);
const found = LinkStep.fromCode(1);
const missing = LinkStep.fromCode(9);
console.log(`${found != null ? found.name : "?"} ${missing == null}`);
console.log(`${Word.None.name} ${Word.Default.ordinal} ${Word.True.eq(Word.Self)} ${local()}`);
console.log(Gear.Park.eq(Gear.Drive).toString());
