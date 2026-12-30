#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Please run as root: sudo ./uninstall.sh"
  exit 1
fi

rm -f /etc/udev/rules.d/50-qca61x4-bt-no-autosuspend.rules
rm -f /usr/lib/systemd/system-sleep/btusb-reload

udevadm control --reload-rules

echo "Removed QCA61x4 Bluetooth suspend fix."
