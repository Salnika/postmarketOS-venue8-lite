#!/bin/sh
set -eu

docker compose run --rm pmbootstrap sh -lc '
  yes y | pmbootstrap --aports /work/pmaports zap
'
