#!/bin/sh
# Builds every example and compares what it prints with its .out file.
#   CRESCENTC  the compiler to use (default: ../bin/crescentc)
cd "$(dirname "$0")"
CC=${CRESCENTC:-../bin/crescentc}
L=../lib
bin=$(mktemp /tmp/crexample.XXXXXX)
pass=0; fail=0
for f in *.cres; do
  extra=""
  case "$f" in sha256.cres) extra="$L/crypto.cres $L/crypto_consts.cres $L/net.cres" ;; esac
  got=$($CC "$f" $extra -o "$bin" 2>&1 && "$bin" 2>&1)
  if [ "$got" = "$(cat "${f%.cres}.out")" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL $f"; echo "$got" | diff "${f%.cres}.out" - | head -10; fi
done
rm -f "$bin"
echo "examples: $pass passed, $fail failed"
[ $fail -eq 0 ]
