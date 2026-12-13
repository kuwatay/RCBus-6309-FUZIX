#!/bin/bash
set -euo pipefail
cd /work
source config/build.env
export PATH=/opt/6809/bin:$PATH
out=$(realpath "$1")
libgcc=$(m6809-unknown-gcc -print-libgcc-file-name)
[[ "$libgcc" = /* && -s "$libgcc" ]]
stage=source
tmp=$(mktemp -d /tmp/fuzix-v04.XXXXXX)
trap 'rc=$?; rm -rf "$tmp"; if ((rc)); then echo "FAIL: $stage (exit $rc); logs: $out" >&2; fi' EXIT
git -C /work/FUZIX archive "$FUZIX_COMMIT" | tar -x -C "$tmp"
cd "$tmp"
export TARGET CPU=6809 USERCPU=6809 FUZIX_ROOT="$tmp" YACC=byacc
export FUZIX_CCOPTS=-O2
stage=library
make TARGET="$TARGET" SHELL=/bin/bash libs
stage=applications
make TARGET="$TARGET" SHELL=/bin/bash apps
[[ -s Applications/util/init && -s Applications/V7/cmd/sh/sh ]]
stage=host-tools
make -C Standalone mkfs ucp fsck
stage=rootfs
cd Standalone/filesystem-src
# Use upstream wrapper to populate issue, then invoke package builder with geometry
# via the wrapper (it accepts fsck exit bit 0 internally).
bash ./build-filesystem -X "$out/rootfs.img" 256 32768
cp ucp-tmp.txt "$out/ucp-tmp.txt"
stage=verify-rootfs
# Verify actual file contents, not only ucp exit status. bput copies from image to host.
# Use listing as a secondary diagnostic; compare read-back binaries to originals.
../ucp "$out/rootfs.img" 'ls /' | tee "$out/root-list.log"
../ucp "$out/rootfs.img" 'ls /bin' | tee "$out/bin-list.log"
../ucp "$out/rootfs.img" 'ls /dev' | tee "$out/dev-list.log"
# bput uses the same relative pathname on host and image; use an isolated directory.
mkdir -p "$tmp/readback/bin"
(cd "$tmp/readback"; ../Standalone/ucp "$out/rootfs.img" 'bput init'; ../Standalone/ucp "$out/rootfs.img" 'bput bin/sh')
cmp "$tmp/readback/init" "$tmp/Applications/util/init"
cmp "$tmp/readback/bin/sh" "$tmp/Applications/V7/cmd/sh/sh"
rc=0
../fsck -y "$out/rootfs.img" > "$out/fsck.log" 2>&1 || rc=$?
cat "$out/fsck.log"
if (( rc != 0 && rc != 1 )) || ! grep -qx 'Done\.' "$out/fsck.log"; then exit 1; fi
