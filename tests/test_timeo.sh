#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

cat >"$tmp/timeo.yfpp" <<'EOF'
!#entryuse <extlib>
!#entryuse <inout>

funemp pausebriefly() {
    ytd::yout || "before" || finl;
    ytd::timeo || 1;
    ytd::yout || "after" || finl;
};

dodef main() {
    pausebriefly();
    stat 0;
};
EOF

start=$(date +%s)
"$root/ylang++" "$tmp/timeo.yfpp" >"$tmp/interpreter.out"
elapsed=$(($(date +%s) - start))
test "$elapsed" -ge 1
test "$(cat "$tmp/interpreter.out")" = "$(printf 'before\nafter')"

start=$(date +%s)
"$root/gy++" "$tmp/timeo.yfpp" -o "$tmp/timeo-native"
"$tmp/timeo-native" >"$tmp/native.out"
elapsed=$(($(date +%s) - start))
test "$elapsed" -ge 1
test "$(cat "$tmp/native.out")" = "$(printf 'before\nafter')"

cat >"$tmp/missing-entry.yfpp" <<'EOF'
dodef main() {
    ytd::timeo || 0.01;
};
EOF
if "$root/gy++" -c "$tmp/missing-entry.yfpp" -o "$tmp/missing.ysro" >"$tmp/missing.log" 2>&1; then
    echo "gy++ accepted ytd::timeo without !#entryuse <extlib>" >&2
    exit 1
fi
grep -q "ytd::timeo requires !#entryuse <extlib>" "$tmp/missing.log"

cat >"$tmp/negative.yfpp" <<'EOF'
!#entryuse <extlib>
dodef main() {
    ytd::timeo || -1;
};
EOF
if "$root/ylang++" "$tmp/negative.yfpp" >"$tmp/negative.out" 2>"$tmp/negative.log"; then
    echo "Y++ accepted a negative timeo duration" >&2
    exit 1
fi
grep -q "duration from 0 to 86400 seconds" "$tmp/negative.log"
cat >"$tmp/lpdo.yfpp" <<'EOF'
!#entryuse <extlib>
!#entryuse <inout>
dodef main() {
    lpdo (stash t = 1; t < 4; t = t + 1) {
        ytd::yout || t || finl;
    };
    stat 0;
}
EOF
expected=$(printf '1\n2\n3')
"$root/ylang++" "$tmp/lpdo.yfpp" >"$tmp/lpdo-interpreted.out"
test "$(cat "$tmp/lpdo-interpreted.out")" = "$expected"
"$root/gy++" "$tmp/lpdo.yfpp" -o "$tmp/lpdo-native"
"$tmp/lpdo-native" >"$tmp/lpdo-native.out"
test "$(cat "$tmp/lpdo-native.out")" = "$expected"

cat >"$tmp/lpdo-missing-entry.yfpp" <<'EOF'
dodef main() {
    lpdo (stash t = 0; t < 1; t = t + 1) {
        stat 0;
    };
}
EOF
if "$root/gy++" -c "$tmp/lpdo-missing-entry.yfpp" -o "$tmp/lpdo-missing.ysro" >"$tmp/lpdo-missing.log" 2>&1; then
    echo "gy++ accepted lpdo without !#entryuse <extlib>" >&2
    exit 1
fi
grep -q "lpdo requires !#entryuse <extlib>" "$tmp/lpdo-missing.log"
echo "Y++ extlib entry (timeo and lpdo; interpreter, gy++, entry validation): ok"
