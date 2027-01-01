import { bytesEq } from "@temperlang/core";

/**
 * @param {Uint8Array} bytes
 * @returns {boolean}
 */
export function isMagic(bytes) {
  return bytesEq(bytes, magic);
}

const bytes = Uint8Array.of(1, 2, 3);
export const magic = bytes;
