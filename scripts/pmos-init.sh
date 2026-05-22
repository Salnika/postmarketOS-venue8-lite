#!/bin/sh
set -eu

docker compose run --rm pmbootstrap sh -lc '
  pmbootstrap --aports /work/pmaports init
'
