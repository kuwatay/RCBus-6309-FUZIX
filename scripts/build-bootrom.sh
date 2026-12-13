#!/bin/bash
set -euo pipefail
cd /work
export PATH=/opt/6809/bin:$PATH
out=$(realpath "$1")
lwasm --6809 --format=raw --output="$out/boot-v02-16k.bin" --list="$out/boot-v02.lst" /work/bootrom/src/boot-v02.asm
python3 - "$out" <<'PY'
from pathlib import Path
import sys
p=Path(sys.argv[1]); b=(p/'boot-v02-16k.bin').read_bytes()
assert len(b)==16384 and b[-2:]==b'\xc0\x00' and b[0x3e00:0x3f00]==b'\xff'*256
(p/'boot-v02-512k.bin').write_bytes(b+b'\xff'*(524288-len(b)))
PY
