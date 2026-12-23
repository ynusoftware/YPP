#!/bin/sh
set -eu
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cat > "$tmp/nll-aliases.yfpp" <<'EOF'
!#entryuse <inout>
nllfunc greet() {
    ytd::yout || "nllfunc-ok" || finl;
};
dodef main() {
    stash result = nllvd;
    greet();
    ytd::yout || type(result) || finl;
    stat 0;
};
EOF
./ylang++ --check "$tmp/nll-aliases.yfpp"
output="$(./ylang++ "$tmp/nll-aliases.yfpp")"
printf '%s\n' "$output" | grep -qx 'nllfunc-ok'
printf '%s\n' "$output" | grep -qx 'void'
./gy++ "$tmp/nll-aliases.yfpp" -o "$tmp/nll-aliases"
output="$("$tmp/nll-aliases")"
printf '%s\n' "$output" | grep -qx 'nllfunc-ok'
printf '%s\n' "$output" | grep -qx 'void'
echo 'PASS: nllvd null value and nllfunc void-function alias in interpreter and native compiler'
