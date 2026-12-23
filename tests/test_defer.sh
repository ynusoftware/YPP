#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
expected=$(printf 'constructing\nconstructor\nbody\nsecond\nfirst\nmain')
interpreted=$("$root/ylang++" "$root/tests/defer.yfpp")
if [ "$interpreted" != "$expected" ]; then
    printf 'defer interpreter output mismatch\nexpected:\n%s\nactual:\n%s\n' "$expected" "$interpreted" >&2
    exit 1
fi
if "$root/ylang++" --check "$root/tests/invalid_defer.yfpp" >/dev/null 2>&1; then
    echo 'top-level defer unexpectedly accepted' >&2
    exit 1
fi
mkdir -p "$root/build"
"$root/gy++" "$root/tests/defer.yfpp" -o "$root/build/defer-native"
native=$("$root/build/defer-native")
if [ "$native" != "$expected" ]; then
    printf 'defer native/fallback output mismatch\nexpected:\n%s\nactual:\n%s\n' "$expected" "$native" >&2
    exit 1
fi
echo 'Y++ defer test: ok'
