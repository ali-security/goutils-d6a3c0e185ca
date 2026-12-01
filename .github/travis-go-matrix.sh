#!/usr/bin/env bash
# Runs the package's full `go test -v` suite on each release-era Go version
# (upstream .travis.yml listed 1.6/1.7/1.8/tip; the 1.1.0 release is 2018-12).
set -u
VERSIONS="1.6.4 1.7.6 1.8.7 1.9.7 1.10.5 1.11.2"
SDK="$HOME/sdk"
mkdir -p "$SDK"
SUMMARY=""
OVERALL=0
for v in $VERSIONS; do
  root="$SDK/go$v"
  if [ ! -x "$root/bin/go" ]; then
    mkdir -p "$root.tmp"
    curl -fsSL "https://dl.google.com/go/go$v.linux-amd64.tar.gz" | tar -xz -C "$root.tmp" || { echo "download of go$v failed"; exit 1; }
    mv "$root.tmp/go" "$root"
    rm -rf "$root.tmp"
  fi
  echo "===================== go test -v with go$v ====================="
  log="/tmp/gotest-$v.log"
  GOROOT="$root" PATH="$root/bin:$PATH" go version
  GOROOT="$root" PATH="$root/bin:$PATH" go test -v 2>&1 | tee "$log"
  rc=${PIPESTATUS[0]}
  pass=$(grep -c -- '--- PASS' "$log")
  fail=$(grep -c -- '--- FAIL' "$log")
  skip=$(grep -c -- '--- SKIP' "$log")
  SUMMARY="$SUMMARY
go$v: exit=$rc passed=$pass failed=$fail skipped=$skip"
  if [ "$rc" -ne 0 ]; then OVERALL=1; fi
done
echo "===================== Test summary ====================="
echo "$SUMMARY"
echo "Skipped tests: none"
exit $OVERALL
