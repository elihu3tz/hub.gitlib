"""Load the actual ELF artifact and verify its public C ABI."""
import ctypes
import hashlib
from pathlib import Path

lib = ctypes.CDLL(str(Path(__file__).resolve().parents[1] / "zig-out/lib/hub.gitlib.so"))
P = ctypes.POINTER(ctypes.c_uint8)
lib.hub_hash.argtypes = [P, ctypes.c_size_t, P]
lib.hub_hash.restype = None
lib.hub_frame_roundtrip.argtypes = [P, P]
lib.hub_frame_roundtrip.restype = None

for data in [b"", b"abc", bytes(range(55)), bytes(range(56)), bytes(range(64)), bytes(range(255))]:
    src = (ctypes.c_uint8 * max(1,len(data)))(*data)
    out = (ctypes.c_uint8 * 136)()
    lib.hub_hash(src, len(data), out)
    raw = bytes(out)
    h256 = hashlib.sha256(data).digest()
    assert raw[:32] == h256
    assert raw[32:64] == (int.from_bytes(h256,"big") >> 1).to_bytes(32,"big")
    assert raw[64:84] == hashlib.sha1(data).digest()
    assert raw[104:] == ((int.from_bytes(h256,"big") & ~1) | (raw[103] & 1)).to_bytes(32,"big")
    if data == b"abc":
        assert raw[84:104].hex() == "0164b8a914cd2a5e74c4f7ff082c4d97f1edf880"
    if not data:
        assert raw[84:104].hex() == "f96cea198ad1dd5617ac084a3d92c6107708c0ef"

src = (ctypes.c_uint8 * 32)(*range(32))
out = (ctypes.c_uint8 * 32)()
lib.hub_frame_roundtrip(src, out)
assert bytes(src) == bytes(out)
print("ELF C ABI smoke tests passed")
