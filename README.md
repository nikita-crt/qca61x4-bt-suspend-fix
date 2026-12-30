# qca61x4-bt-suspend-fix

Workaround for **Qualcomm Atheros QCA61x4 (`0cf3:e300`)** Bluetooth adapters disappearing after suspend-to-RAM (`PM: suspend entry (deep)`) on Linux (tested on CachyOS / Arch Linux).

## Symptoms

After waking a laptop from suspend:
- `bluetoothctl show` reports `No default controller available`
- `lsusb` no longer lists `0cf3:e300 Qualcomm Atheros Communications QCA61x4 Bluetooth 4.0`
- `rfkill list` shows Bluetooth is **not** soft- or hard-blocked
- Kernel journal shows:
  ```text
  usbcore: deregistering interface driver btusb
  Bluetooth: hci0: urb ... failed to resubmit (2)
  PM: suspend entry (deep)
  ```

## Why it happens

A simple `sleep 2 && modprobe btusb` sleep hook can race with the QCA61x4 re-enumerating on the USB bus after deep sleep, and USB autosuspend can put the Bluetooth controller back to sleep before it stabilizes.

## What this installs

1. **`/etc/udev/rules.d/50-qca61x4-bt-no-autosuspend.rules`** — Disables USB autosuspend (`power/control="on"`) for `0cf3:e300`.
2. **`/usr/lib/systemd/system-sleep/btusb-reload`** — Unloads `btusb` before suspend, then on resume polls `/sys/bus/usb/devices/*` for up to 12 seconds until `0cf3:e300` reappears, enforces `power/control=on`, reloads `btusb`, and runs `systemctl try-restart bluetooth`.

## Install

```bash
git clone https://github.com/nikita-crt/qca61x4-bt-suspend-fix.git
cd qca61x4-bt-suspend-fix
chmod +x install.sh uninstall.sh
sudo ./install.sh
```

## Verify

Check that your adapter is visible:
```bash
lsusb | grep 0cf3:e300
bluetoothctl show
```

## Uninstall

```bash
sudo ./uninstall.sh
```

## Nota en español

Solución para laptops con chip Bluetooth **Qualcomm Atheros QCA61x4 (`0cf3:e300`)** cuyo Bluetooth desaparece después de suspender (`No default controller available`). Desactiva el `autosuspend` USB del chip mediante `udev` y agrega un hook de `systemd-sleep` que espera hasta 12 segundos a que el dispositivo vuelva a aparecer antes de recargar `btusb` y reiniciar `bluetooth`.

> **Verified on:** Lenovo IdeaPad Gaming 3 15ARH05 (82EY) · CachyOS · Linux `7.3.7-2-cachyos` (restores `0cf3:e300` and `hci0` firmware within ~1 second after deep suspend). Feedback across other kernels and laptop models is welcome via Issues/PRs.

## License

MIT
