#!/bin/sh
set -eu

PACKAGE="${1:-device-dell-venue8pro-custom}"

"$(dirname "$0")/pmaports-sync-overlay.sh"

docker compose run --rm pmbootstrap sh -lc "
  pmbootstrap --aports /work/pmaports build \"$PACKAGE\"
"
