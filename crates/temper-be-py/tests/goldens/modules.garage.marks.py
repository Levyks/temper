__all__ = ('magic', 'is_magic')


def is_magic(bytes: bytes, /) -> bool:
    return bytes == magic


_bytes: bytes = bytes([1, 2, 3])
magic: bytes = _bytes
