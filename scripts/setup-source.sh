#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
source config/build.env
if [[ ! -d FUZIX/.git && ! -f FUZIX/.git ]]; then
  git clone "${FUZIX_URL:-https://github.com/EtchedPixels/FUZIX.git}" FUZIX
fi
if ! git -C FUZIX cat-file -e "$FUZIX_COMMIT^{commit}"; then
  git -C FUZIX fetch origin "$FUZIX_COMMIT"
fi
git -C FUZIX cat-file -e "$FUZIX_COMMIT^{commit}"
echo "PASS: source $FUZIX_COMMIT (build uses git archive, not working tree)"
