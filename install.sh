#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Please run as root: sudo ./install.sh"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

install -Dm644 "${SCRIPT_DIR}/50-qca61x4-bt-no-autosuspend.rules" \
  /etc/udev/rules.d/50-qca61x4-bt-no-autosuspend.rules

install -Dm755 "${SCRIPT_DIR}/btusb-reload" \
  /usr/lib/systemd/system-sleep/btusb-reload

udevadm control --reload-rules
udevadm trigger --subsystem-match=usb --attr-match=idVendor=0cf3 --attr-match=idProduct=e300 || true

echo "Installed:"
echo "  - /etc/udev/rules.d/50-qca61x4-bt-no-autosuspend.rules"
echo "  - /usr/lib/systemd/system-sleep/btusb-reload"
echo ""
echo "Suspend and resume to test, or verify with: bluetoothctl show"
