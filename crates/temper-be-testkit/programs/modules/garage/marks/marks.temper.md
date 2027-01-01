# Marks

A module whose top level only makes values, one read by another that's
exported.

    export let magic: Bytes = hex"01 02 03";
    export let isMagic(bytes: Bytes): Boolean { bytes == magic }
