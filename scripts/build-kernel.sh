#!/bin/bash
set -euo pipefail
cd /work
source config/build.env
export PATH=/opt/6809/bin:$PATH TARGET VERSION SUBVERSION='""' FUZIX_CCOPTS=-O2
out=$(realpath "$1")
work=$(mktemp -d /tmp/fuzix-kernel.XXXXXX)
trap 'rm -rf "$work"' EXIT
git -C /work/FUZIX archive "$FUZIX_COMMIT" | tar -x -C "$work"
export FUZIX_ROOT="$work"
cd "$work"
while IFS= read -r p; do
  git apply --check "/work/patches/$p"
  git apply "/work/patches/$p"
  cp "/work/patches/$p" "$out/"
done < /work/patches/series
make -C Kernel TARGET="$TARGET" PLATFORM_NAME="$PLATFORM_NAME" V=1 SHELL=/bin/bash
plat=Kernel/platform/platform-rcbus-6809
bash Kernel/tools/lw-checkmap Kernel/fuzix.map
cp Kernel/fuzix.bin Kernel/fuzix.map "$plat/fuzix.img" "$plat/fuzix.high" "$out/"
python3 - "$out" <<'PY'
from pathlib import Path
import sys
p=Path(sys.argv[1]); k=(p/'fuzix.img').read_bytes(); h=(p/'fuzix.high').read_bytes()
assert len(k)==53248 and k[:2]==b'\x68\x09' and k[49152:]==h and len(h)==4096
assert b'rcbus-6309' in k
assert b'VDP timer: 10 ticks delivered' not in k
PY
