#!/bin/sh
set -eu

mkdir -p /home/builder/.local/var/pmbootstrap /home/builder/.cache
chown builder:builder \
	/home/builder/.local \
	/home/builder/.local/var \
	/home/builder/.local/var/pmbootstrap \
	/home/builder/.cache \
	2>/dev/null || true

# Preserve chroot ownership, but repair the shared abuild/package paths used by
# the pmos user inside the chroots.
for path in \
	/home/builder/.local/var/pmbootstrap/config_abuild \
	/home/builder/.local/var/pmbootstrap/packages
do
	if [ -d "$path" ]; then
		chown -R 12345:12345 "$path" 2>/dev/null || true
	fi
done

if [ -d /proc/sys/fs/binfmt_misc ] && [ ! -f /proc/sys/fs/binfmt_misc/register ]; then
	mount -t binfmt_misc binfmt_misc /proc/sys/fs/binfmt_misc 2>/dev/null || true
fi

if command -v update-binfmts >/dev/null 2>&1; then
	update-binfmts --enable qemu-x86_64 2>/dev/null || true
elif [ -x /usr/sbin/update-binfmts ]; then
	/usr/sbin/update-binfmts --enable qemu-x86_64 2>/dev/null || true
fi

if [ "$#" -eq 0 ]; then
	set -- bash
fi

exec sudo -H -u builder env \
	PATH="$PATH" \
	XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-/home/builder/.local/var/pmbootstrap/config}" \
	"$@"
