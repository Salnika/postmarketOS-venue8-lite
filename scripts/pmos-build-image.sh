#!/bin/sh
set -eu

EXTRA_PACKAGE="${1:-device-dell-venue8pro-custom}"
PMOS_USER_PASSWORD="${PMOS_USER_PASSWORD:-147147}"

"$(dirname "$0")/pmaports-sync-overlay.sh"

docker compose run --rm pmbootstrap sh -lc '
  pmbootstrap --aports /work/pmaports install --password "$1" --add "$2"
' sh "$PMOS_USER_PASSWORD" "$EXTRA_PACKAGE"
