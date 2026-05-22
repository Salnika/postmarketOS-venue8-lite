# device-dell-venue8pro-custom

Supplemental postmarketOS package for Dell Venue 8 Pro experiments.

The image still uses `generic/x86_64` as the base device. This package adds only
Venue 8 Pro-specific configuration, diagnostic scripts, zram-oriented sysctl
settings, and starter Squeekboard layouts.

## Installed files

- `/etc/sysctl.d/99-venue8pro.conf`
- `/etc/modprobe.d/venue8pro.conf`
- `/etc/profile.d/venue8pro.sh`
- `/usr/bin/venue8-healthcheck`
- `/usr/bin/venue8-collect-info`
- `/usr/bin/venue8-apply-user-settings`
- `/usr/share/squeekboard/keyboards/fr-tablet.yaml`
- `/usr/share/squeekboard/keyboards/terminal/terminal-tablet.yaml`
- `/usr/share/venue8pro/deviceinfo.reference`
- `/usr/share/venue8pro/README.md`

`deviceinfo` is installed as a reference file instead of replacing
`/etc/deviceinfo`, because the package is meant to be added on top of the
selected `generic/x86_64` device during this iteration.

## First boot

Run:

```sh
venue8-healthcheck
venue8-collect-info /tmp/venue8-hardware-info.txt
venue8-apply-user-settings
```

Copy the hardware inventory output back to the root project file
`docs/hardware-inventory.md`.
