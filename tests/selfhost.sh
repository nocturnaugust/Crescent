#!/bin/sh
# Rebuild crescentc with itself three times and check the result is stable.
#   sh tests/selfhost.sh            check only
#   sh tests/selfhost.sh --install  also replace bin/crescentc with the result
# The first build uses --rt lib/rt.cres so runtime edits are picked up; later
# builds use the runtime carried inside the compiler.
set -e
cd "$(dirname "$0")/.."
S="compiler/front.cres compiler/check.cres compiler/gen.cres compiler/main.cres"
t=$(mktemp -d /tmp/crself.XXXXXX)
bin/crescentc --rt lib/rt.cres $S -o "$t/s1"
"$t/s1" --rt lib/rt.cres $S -o "$t/s2"
"$t/s2" $S -o "$t/s3"
"$t/s3" $S -o "$t/s4"
if cmp -s "$t/s3" "$t/s4"; then
  echo "fixed point: $(sha256sum "$t/s4" | cut -c1-16) ($(wc -c < "$t/s4") bytes)"
else
  echo "NOT a fixed point"; exit 1
fi
if [ "$1" = "--install" ]; then cp "$t/s4" bin/crescentc; echo "installed bin/crescentc"; fi
rm -rf "$t"
