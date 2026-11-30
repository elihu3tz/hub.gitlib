# hub.gitlib

Zig 0.14.1 project with sibling Git submodules hash-core and hybrid-frame.
Build with Git Bash or Bash:

    git submodule update --init --recursive
    bash build.sh

Output: zig-out/lib/hub.gitlib.so (Linux x86_64 ELF, ReleaseSmall).
On Linux x86_64, run the binary ABI smoke test:

    python3 tests/smoke.py

The C header is hub.h. Provide a non-null input pointer and an output buffer of 136 bytes to hub_hash. Output offsets: SHA256 0, SHA255 32, SHA1 64, SHA0 84, HYBRID 104.
Digests are big-endian. SHA255 is SHA256 shifted right by one; HYBRID replaces the SHA256 low bit with SHA0's low bit. Neither is a standardized hash. SHA0 and SHA1 are legacy and not recommended for security-sensitive use.

Frame serialization uses little-endian fields at byte offsets 0, 1, 21, 24 (u8/u160/u24/u64). The 32-byte frame is not a recovery mechanism for missing source bytes.
The original hub.gitlib.so input was not provided; no matching original hash or size is claimed.

GitHub Actions builds and tests on pushes and pull requests. For private sibling repositories, configure a read-only SUBMODULE_TOKEN secret in hub.gitlib with access to both dependencies. Public sibling repositories do not require a cross-repository secret.
