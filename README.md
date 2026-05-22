# pmOS Venue8 Lite

This project builds a local postmarketOS image for the Dell Venue 8 Pro.

The root directory only orchestrates the build. The postmarketOS `pmaports`
working tree lives in `src/pmaports-venue8`, and flashable artifacts are exported
to `out/`.

## Layout

```txt
betterPostMarket/
├── AGENT.md
├── INIT.md
├── specs-pmos-venue8-lite.md
├── Dockerfile.pmbootstrap
├── docker-compose.yml
├── docker-compose.linux.yml
├── docs/
├── pmaports-overlay/
├── scripts/
├── src/
│   └── pmaports-venue8/
└── out/
```

## Bootstrap

```sh
git clone https://gitlab.postmarketos.org/postmarketOS/pmaports.git src/pmaports-venue8
cd src/pmaports-venue8
git checkout -b venue8-lite
cd ../..
cp AGENT.md src/pmaports-venue8/AGENT.md
```

The custom pmaports files are versioned in `pmaports-overlay/`. Sync them into
the local pmaports checkout with:

```sh
./scripts/pmaports-sync-overlay.sh
```

The build scripts call this sync step automatically before building.

## Docker workflow

Build the pmbootstrap container:

```sh
docker compose build
```

Open a shell in the build container:

```sh
./scripts/pmos-shell.sh
```

Initialize pmbootstrap:

```sh
./scripts/pmos-init.sh
```

During `pmbootstrap init`, choose:

```txt
Vendor: generic
Device codename: x86_64
User interface: phosh
```

Verify the active aports tree:

```sh
./scripts/pmos-status.sh
```

The `aports` value must be:

```txt
/work/pmaports
```

## Build

Build the custom device package:

```sh
./scripts/pmos-build-package.sh
```

Generate an image that includes the custom package:

```sh
./scripts/pmos-build-image.sh
```

By default, the generated user password is `147147` for local test images. To
override it:

```sh
PMOS_USER_PASSWORD='change-me' ./scripts/pmos-build-image.sh
```

Export flashable artifacts to `out/`:

```sh
./scripts/pmos-export.sh
```

Expected outputs are files such as:

```txt
out/postmarketOS-venue8-lite.img
out/postmarketOS-venue8-lite.img.xz
```

The exact filename exported by pmbootstrap may vary, so `pmos-export.sh` also
copies the native pmbootstrap export candidates before creating stable
`postmarketOS-venue8-lite.*` aliases when possible.

On a Linux build VM, use the Compose override if pmbootstrap cannot see loop
partition nodes such as `/dev/loop0p1`:

```sh
export COMPOSE_FILE=docker-compose.yml:docker-compose.linux.yml
```

The generated image is intentionally not committed to git. The last generated
compressed artifact had this checksum:

```txt
1b0197d15568a8e3c1f2ac8b8a7ec8ba8fc8502de2831c9be00de7ad135cd23c  postmarketOS-venue8-lite.img.xz
```

## First boot checks

On the Dell Venue 8 Pro, verify:

- Phosh starts.
- Touch input works.
- Squeekboard works.
- Wi-Fi works.
- zram is active.

Then run:

```sh
venue8-healthcheck
venue8-collect-info /tmp/venue8-hardware-info.txt
```

Copy the collected output back into `docs/hardware-inventory.md`.
