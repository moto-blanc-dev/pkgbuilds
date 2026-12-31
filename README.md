# moto-blanc-dev Arch Linux (`aarch64`) PKGBUILDs

Unified PKGBUILD repository for **Motorola Razr Fold (`blanc` / SM8845)** Arch Linux `aarch64` packages distributed via [mirror.renegade-project.tech](https://mirror.renegade-project.tech/arch/aarch64).

## Package Inventory

| Package | Version | Type | Notes |
| --- | --- | --- | --- |
| `linux-moto-blanc` | `7.4.0-1` | Device-specific | Mainline Linux 7.4 (`7.4.0-moto-blanc`, clean formal release string) |
| `moto-blanc-config` (+ `alsa-ucm-conf-moto-blanc`, `moto-blanc-fold-switch`) | `1.0.0-1` | Device-specific (`any`) | Non-conflicting hardware/firmware/modem/sensor/sleep/ESP configs, ALSA UCM2, KDE+GNOME fold switcher |
| `android-apns-conf` | `2026.12-1` | Generic (`any`) | Global Android/LineageOS APN database |
| `81voltd` | `1.2.0-1` | Upstream | Qualcomm QRTR VoLTE/VoNR IMS daemon |
| `hexagonrpc-moto-blanc` | `0.5.0-1` | Patched upstream | Hexagon FastRPC daemon + RW staged persist sensor patch |
| `modemmanager-qmap` | `1.24.2-2` | Generic suffix | ModemManager + upstream MR !1442 QMAP netlink UAF fix + DSDS primary active slot fix |
| `libfprint-moto-blanc` | `1.94.100-8` | Patched upstream | Goodix Milan-F driver with `libgoodix-qtee` v1.0.1, boot calibration and fingerprint wake recovery |
| `mesa-adreno8` (+ `vulkan-freedreno-adreno8`, `vulkan-mesa-implicit-layers-adreno8`) | `1:27.0.0-1` | Generic suffix | Mesa 27.0 preview with Adreno Gen8 / 829 (Freedreno + Turnip) |
| `robot-shell` (+ `-wm`, `-bridge`, `-dm`) | `1.0.0-1` | Self-developed | Robot Shell Wayland host + Linux bridge + greetd DM (LineageOS images hosted on Cloudflare R2) |
| [`robot-shell-images`](https://github.com/moto-blanc-dev/robot-shell-images) | `1.0.1-1` | Self-developed (`any`) | `robot-images` CLI for verified LineageOS updates and rollback on the next Linux boot |
| `moto-blanc-installer` | `1.0.1-1` | Self-developed | Touch-first Qt6/QML Material 3 live system installer |

Unmodified Qualcomm base daemons (`qrtr`, `rmtfs`, `tqftpserv`, `qmic`, `qbootctl`) and `steam` are consumed directly from `[renegade-project]` without duplication.

## Cross-Compiling on `x86_64`

```bash
./cross/gen-cross-env.sh /path/to/sysroot-aarch64 ./build-cross
./cross/build-all.sh /path/to/sysroot-aarch64 ./out-aarch64
```
