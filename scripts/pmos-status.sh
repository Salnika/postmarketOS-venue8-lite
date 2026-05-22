#!/bin/sh
set -eu

docker compose run --rm pmbootstrap sh -lc '
  pmbootstrap --aports /work/pmaports status
  echo
  echo "aports:"
  pmbootstrap --aports /work/pmaports config aports
'
