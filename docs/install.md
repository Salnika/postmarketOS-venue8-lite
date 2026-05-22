# Install Notes

## Build Host

Use Docker Desktop on macOS for package and image builds when it supports the
required loop and image operations. If Docker Desktop blocks image generation,
use a lightweight Linux VM in UTM and keep the same project layout:

```txt
src/pmaports-venue8
out
```

## Build Commands

```sh
docker compose build
./scripts/pmaports-sync-overlay.sh
./scripts/pmos-init.sh
./scripts/pmos-status.sh
./scripts/pmos-build-package.sh
./scripts/pmos-build-image.sh
./scripts/pmos-export.sh
```

`./scripts/pmos-build-image.sh` uses `147147` as the default password for the
local test user. Override it with `PMOS_USER_PASSWORD` when needed:

```sh
PMOS_USER_PASSWORD='change-me' ./scripts/pmos-build-image.sh
```

`./scripts/pmos-status.sh` must show:

```txt
aports:
/work/pmaports
```

On a Linux VM, use the loop-device override before running the Docker commands
if image generation cannot see `/dev/loop0p1` from inside the container:

```sh
export COMPOSE_FILE=docker-compose.yml:docker-compose.linux.yml
```

## Flash

Copy the image from `out/` to the Windows machine and flash it with balenaEtcher
or Rufus. With Rufus, use a raw/DD-style write mode if prompted.
