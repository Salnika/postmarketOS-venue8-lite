# Venue8 Lite Test Plan

## Boot

- Cold boot five times.
- Reboot five times.
- Power off completely, then boot again.
- Boot on battery.

Success: login is reachable, Phosh starts, and touch input works.

## Touch And Keyboard

- Tap, double tap, scroll, and drag.
- Open Squeekboard.
- Type a long sentence.
- Type shell commands with the terminal layout.

Success: no touch loss and no severe input latency.

## Wi-Fi

```sh
nmcli device
nmcli radio wifi
ping -c 5 postmarketos.org
doas apk update
```

Success: Wi-Fi connects after boot and reconnects after reboot.

## zram And Memory

```sh
free -h
zramctl
htop
```

Success: zram is active and the system remains responsive after opening the
terminal and keyboard.

## GPU

```sh
dmesg | grep -Ei 'i915|drm|kms|error|fail'
```

Success: no compositor crash and no persistent black screen.

## Suspend

```sh
loginctl suspend
journalctl -b | grep -Ei 'suspend|resume|i915|wifi|touch'
```

Success: touch and Wi-Fi still work after resume. Suspend is not a V0 blocker if
boot, touch, keyboard, Wi-Fi, and zram are working.
