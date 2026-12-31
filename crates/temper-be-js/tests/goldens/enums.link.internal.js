import { type } from "@temperlang/core";

/** @type {LinkStep} */
let LinkStep$Wait;
/** @type {LinkStep} */
let LinkStep$SendTest;
/** @type {LinkStep} */
let LinkStep$Close;

export class LinkStep extends type() {
  /** @returns {LinkStep} */
  static get Wait() {
    return LinkStep$Wait;
  }

  /** @returns {LinkStep} */
  static get SendTest() {
    return LinkStep$SendTest;
  }

  /** @returns {LinkStep} */
  static get Close() {
    return LinkStep$Close;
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
   * @param {LinkStep} other
   * @returns {boolean}
   */
  eq(other) {
    return this.#ordinal === other.#ordinal;
  }

  /** @returns {boolean} */
  get ends() {
    return this.eq(LinkStep.Close);
  }

  /**
   * @param {number} code
   * @returns {LinkStep | null}
   */
  static fromCode(code) {
    if (code === 0) {
      return LinkStep.Wait;
    } else if (code === 1) {
      return LinkStep.SendTest;
    } else if (code === 2) {
      return LinkStep.Close;
    } else {
      return null;
    }
  }
}

LinkStep$Wait = new LinkStep(0, "Wait");
LinkStep$SendTest = new LinkStep(1, "SendTest");
LinkStep$Close = new LinkStep(2, "Close");
