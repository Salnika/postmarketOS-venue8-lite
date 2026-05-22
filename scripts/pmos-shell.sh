#!/bin/sh
set -eu

"$(dirname "$0")/pmaports-sync-overlay.sh"

docker compose run --rm pmbootstrap bash
