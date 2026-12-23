#!/bin/sh
set -eu
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

./ylang++ --check tests/funemp.yfpp
output="$(./ylang++ tests/funemp.yfpp)"
printf '%s\n' "$output" | grep -qx 'header-ok'
printf '%s\n' "$output" | grep -qx 'local-ok'

./gy++ tests/funemp.yfpp -o build/funemp-native
native_output="$(./build/funemp-native)"
printf '%s\n' "$native_output" | grep -qx 'header-ok'
printf '%s\n' "$native_output" | grep -qx 'local-ok'

if ./ylang++ --check tests/invalid_funemp_return.yfpp >"$tmp" 2>&1; then
    echo "expected a value return from funemp to fail" >&2
    exit 1
fi
grep -q "funemp functions cannot return a value" "$tmp"

if ./ylang++ --check tests/invalid_top_level_define.yfpp >"$tmp" 2>&1; then
    echo "expected a file-scope define in .yfpp to fail" >&2
    exit 1
fi
grep -q "define is only allowed" "$tmp"
