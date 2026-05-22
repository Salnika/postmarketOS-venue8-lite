# Troubleshooting

## pmbootstrap Uses The Wrong Aports Tree

Run:

```sh
./scripts/pmos-status.sh
```

If it does not print `/work/pmaports`, reinitialize:

```sh
./scripts/pmos-init.sh
```

## Docker Image Build Fails On macOS

Docker Desktop may fail during image creation because of loop devices, mounts, or
partition image operations. If package builds work but image generation fails,
switch to a Linux VM in UTM and keep the same project layout.

Known Docker Desktop failure:

```txt
ERROR: Unable to find the first partition of /dev/loop0, expected it to be at /dev/loop0p1!
```

At that point the custom package build is still valid, but Docker Desktop did
not expose the loop partition nodes that pmbootstrap needs to assemble the
flashable disk image. Run the same commands in a Linux VM:

```sh
docker compose build
./scripts/pmos-status.sh
./scripts/pmos-build-package.sh
./scripts/pmos-build-image.sh
./scripts/pmos-export.sh
```

If the Linux VM reaches the same error while `/dev/loop0p1` exists on the host
but not in the container, run the pmbootstrap commands with the Linux Compose
override:

```sh
export COMPOSE_FILE=docker-compose.yml:docker-compose.linux.yml
docker compose build
./scripts/pmos-status.sh
./scripts/pmos-build-package.sh
./scripts/pmos-build-image.sh
./scripts/pmos-export.sh
```

## Graphical Boot Fails

Use a safe boot entry if available. Keep `nomodeset` for recovery only; do not
add it to the normal boot path because it can break GPU acceleration.

## Bay Trail Suspend Instability

Do not add `intel_idle.max_cstate=1` by default. Test it only if logs show
suspend or resume freezes, and document the battery and heat impact.
