#!/usr/bin/bash
set -u
export LC_ALL=C
if response=$(timeout 5s fprintd-list "$(id -un)" 2>&1); then
    count=$(awk '/^[[:space:]]*-[[:space:]]*#[0-9]+:/ { count++ } END { print count+0 }' <<< "$response")
    if [[ "$response" == *"Using device "* ]]; then
        sensor=ready
    elif [[ "$response" == *"devices"* ]]; then
        sensor=missing
    else
        sensor=error
    fi
elif [[ "$response" == *"No devices available"* ]]; then
    sensor=missing
    count=0
else
    sensor=error
    count=0
fi
usb=0
if command -v lsusb >/dev/null && lsusb -d 06cb:00b7 >/dev/null 2>&1; then
    usb=1
fi
lock=0
if [[ -r /etc/pam.d/omarchy-lock-fingerprint ]]; then
    lock=1
fi
printf '%s %d %d %d\n' "$sensor" "$count" "$usb" "$lock"
