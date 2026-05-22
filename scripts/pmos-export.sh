#!/bin/sh
set -eu

mkdir -p out

docker compose run --rm pmbootstrap sh -lc '
  pmbootstrap --aports /work/pmaports export

  echo
  echo "Available exports:"
  find /tmp/postmarketOS-export -maxdepth 2 \( -type f -o -type l \) -print || true

  echo
  echo "Copying export candidates to /work/out..."
  find /tmp/postmarketOS-export -maxdepth 2 \( -type f -o -type l \) \
    \( -name "*.img" -o -name "*.img.xz" -o -name "*.tar" -o -name "*.tar.xz" -o -name "*.boot.img" \) \
    -exec cp -L {} /work/out/ \; || true
'

first_img="$(find out -maxdepth 1 -type f -name '*.img' ! -name 'postmarketOS-venue8-lite.img' | head -1 || true)"
first_xz="$(find out -maxdepth 1 -type f -name '*.img.xz' ! -name 'postmarketOS-venue8-lite.img.xz' | head -1 || true)"

if [ -n "$first_img" ]; then
  cp "$first_img" out/postmarketOS-venue8-lite.img
fi

if [ -n "$first_xz" ]; then
  cp "$first_xz" out/postmarketOS-venue8-lite.img.xz
fi

echo
echo "Files in ./out:"
ls -lh out || true
