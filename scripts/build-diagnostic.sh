#!/bin/bash
set -euo pipefail
cd /work
out=$(realpath "$1")
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -R diagnostic/. "$tmp/"
make -C "$tmp" all
(cd "$tmp/build"; sha256sum -c /work/tests/reference/diagnostic-SHA256SUMS)
cp "$tmp/build/"*.bin "$tmp/build/"*.lst "$out/"
