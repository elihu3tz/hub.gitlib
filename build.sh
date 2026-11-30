#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
zig_bin="${ZIG:-zig}"
mkdir -p zig-out/lib
args=(--dep hash-core --dep hybrid-frame -Mroot=src/main.zig -Mhash-core=deps/hash-core/src/hash.zig -Mhybrid-frame=deps/hybrid-frame/src/frame.zig)
"$zig_bin" test deps/hash-core/src/hash.zig
"$zig_bin" test deps/hybrid-frame/src/frame.zig
"$zig_bin" test "${args[@]}"
"$zig_bin" build-lib -dynamic -O ReleaseSmall -target x86_64-linux-gnu "${args[@]}" -femit-bin=zig-out/lib/hub.gitlib.so
