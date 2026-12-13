#!/bin/bash
set -euo pipefail
cd /work
source config/build.env
mkdir -p output
out=$(mktemp -d /work/output/v1.0-rc1-XXXXXXXX)
exec > >(tee "$out/build.log") 2>&1
stage=preflight
trap 'rc=$?; if ((rc)); then echo "FAIL: $stage; logs: $out" >&2; fi' EXIT
git -C FUZIX cat-file -e "$FUZIX_COMMIT^{commit}"
printf '%s\n' "$FUZIX_COMMIT" > "$out/FUZIX_COMMIT.txt"
cp /opt/6809/share/build-info/* "$out/"
for stage in kernel userland bootrom diagnostic; do
  echo "=== $stage ==="
  bash "scripts/build-$stage.sh" "$out"
done
stage=assemble
python3 scripts/assemble-cf.py "$out/fuzix.img" "$out/rootfs.img" "$out/cf-image.img"
stage=verify
python3 scripts/verify-images.py "$out"
(cd "$out"; sha256sum *.img *.bin *.patch fuzix.high > SHA256SUMS; sha256sum -c SHA256SUMS)
printf '%s\n' "${out##*/}" > output/latest.tmp
mv output/latest.tmp output/latest
echo "PASS: $out"
