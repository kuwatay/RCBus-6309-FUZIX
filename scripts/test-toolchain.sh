#!/bin/bash
set -euo pipefail
export PATH=/opt/6809/bin:$PATH
mkdir -p /work/output /work/docs
exec > >(tee /work/docs/toolchain-test.log) 2>&1
[[ $(m6809-unknown-gcc -dumpmachine) == m6809-unknown ]]
m6809-unknown-gcc --version
lwasm --version
lwlink --version
lwar --version
[[ $(awk 'BEGIN {print strtonum("0x1234")}') == 4660 ]]
work=$(mktemp -d /tmp/test6809.XXXXXX)
trap 'rm -rf "$work"' EXIT
cd "$work"
cat > test.asm <<'ASM'
        org $1000
start   lda #$55
        ldb #$aa
        ldx #$1234
        rts
        end start
ASM
lwasm --6809 --format=raw --output=test.bin test.asm
[[ $(xxd -p test.bin) == 8655c6aa8e123439 ]]
cat > test.c <<'C'
unsigned int add(unsigned int a, unsigned int b) { return a + b; }
C
m6809-unknown-gcc -Os -S test.c -o test.s
m6809-unknown-gcc -Os -c test.c -o test.o
m6809-unknown-gcc -c -Wall -Os -msoft-reg-count=0 -mfar-stack-param \
    -fno-cprop-registers -mcode-section=.text -mfar-code-page=1 test.c -o test-fuzix.o
cat > link.asm <<'ASM'
        section code
start   lda #$55
        rts
        endsection
ASM
# Explicit object/link test, independent of GCC runtime libraries.
lwasm --6809 --format=obj --output=link.o link.asm
printf 'section code load 1000\n' > link.script
lwlink --format=raw --script=link.script --output=link.bin link.o
[[ $(xxd -p link.bin) == 865539 ]]
test -s test-fuzix.o
printf 'PASS: assembler, linker, C compiler, FUZIX options, GNU awk\n'
