# RCBus-6309-FUZIX

**A FUZIX port for a home-built HD63C09E-based RCBus computer.**

English | [日本語](README-jp.md)

RCBus-6309-FUZIX brings a small Unix-like operating system to a bank-switched 8-bit computer. It builds on the existing FUZIX `rcbus-6809` port, keeping upstream changes small while adapting the serial console, system timer and boot process to the target hardware.

The project includes a CF boot loader, a hardware diagnostic ROM and a Docker-based cross-build environment that builds the kernel, standard FUZIX userland and bootable CF image from source.

## Project status

**v1.0-rc1 — release candidate (2026-12-12).**

Port v0.5 and Boot ROM v0.2 have been tested on real hardware, including automatic boot, root filesystem mounting, login and shell access. Earlier v0.4 tests also demonstrated file creation, background processes and OS timer operation.

The reorganized v1.0-rc1 build has passed `make all`, `make verify` and `make release`. Its kernel and boot ROM are byte-for-byte identical to the hardware-tested v0.5 artifacts. The newly built CF image still requires its final hardware regression test before the v1.0 release.

On December 13, 2026, FUZIX also booted and completed a sequential CF read test at 4 MHz using a 16 MHz oscillator. This is experimental overclocking, not a rated operating condition or completion of the v1.0-rc1 regression test.

## Features

- HD63C09E running in 6809-compatible mode at 3 MHz (standard configuration).
- Experimental 4 MHz operation with a 16 MHz oscillator; approximately 93.1 KiB/s in a 2 MiB sequential CF read test.
- 512 KiB SRAM and 512 KiB Flash ROM with a four-window banked MMU.
- 115200 bps serial console using a 16C2552 dual UART.
- Approximately 10 Hz OS timer derived from the TMS9918A vertical blank interrupt (divide by six).
- 8-bit IDE/CompactFlash storage and automatic boot from `hda1`.
- Standard FUZIX libraries, init, login, shell and Unix utilities.
- Hardware diagnostic ROM with RAM, MMU, CF and interrupt tests.
- Source-based build using a pinned FUZIX commit and three ordered patches.
- SD and RTC support retained in software for future hardware expansion.

## Hardware

| Component | Specification |
|---|---|
| CPU | Hitachi HD63C09E, 6809-compatible mode |
| Clock | E/Q 3 MHz (12 MHz oscillator); experimental 4 MHz (16 MHz oscillator) |
| Flash | SST39SF040, 512 KiB |
| RAM | 512 KiB SRAM |
| MMU | 74HCT670, four 16 KiB windows |
| Serial | 16C2552, 1.8432 MHz UART clock |
| Video/timer | TMS9918A, approximately 60 Hz VBlank |
| Storage | 8-bit IDE CF master; tested with a 256 MB CF card |
| Bus | RCBus / RC2014-style home-built system |

The companion hardware project is `RCBus-6309` (hardware documentation, photographs and diagnostic firmware; derived design files are pending licensing clarification). The repository URL will be added once confirmed.

### I/O map

| Address (hex) | Function |
|---|---|
| `FE00–FEFF` | Always-visible I/O window |
| `FE10–FE17` | CF/IDE registers |
| `FE78–FE7B` | MMU page registers |
| `FE7C` | MMU enable |
| `FE98` / `FE99` | VDP data / control and status |
| `FEC0–FEC7` | UART A (console) |
| `FEC8–FECF` | UART B |

Flash pages are `00–1F`; RAM pages are `20–3F`. UART and VDP share the CPU IRQ line. This port requires the specified memory and I/O mapping; it is not a generic image for all RC2014 machines.

## Initial public distribution

The initial release is source-based: reviewed project source, porting patches, build definitions and documentation. The upstream checkout (`FUZIX/`), generated images (`output/`) and archives (`release/`) are kept locally and excluded from Git. Prebuilt FUZIX binaries, CF/root filesystem images, upstream source bundles and container archives are not distributed until their applicable redistribution requirements have been reviewed. `make release` below creates a local archive, not an instruction to upload it to GitHub.

## Build from source

### Requirements

- macOS or Linux with Docker and Docker Compose v2.
- Git, GNU-compatible Make and Bash on the host.
- Internet access for the initial source and toolchain downloads.
- Support for `linux/amd64` containers (including emulation on Apple Silicon).

The build has been exercised on an Apple Silicon Mac using Docker Desktop. The container uses Debian 12, GCC6809 4.6.4 with `gcc6809lw-4.6.4-11.patch`, LWTOOLS 4.26 (revision `5fd002162beb`) and libgcc.

### Quick start

Clone this project using the URL shown on its GitHub repository page, enter the checkout, and run:

```sh
make setup
make all
make verify
make release
```

`make setup` obtains FUZIX and builds the Docker toolchain. `make all` builds the kernel, libraries, applications, filesystem, boot ROM and diagnostic ROM. `make verify` checks image layout and SHA-256 checksums. `make release` packages the latest successful build in `release/`.

To use an existing FUZIX repository or local Git bundle instead of the default upstream URL:

```sh
FUZIX_URL=/absolute/path/to/FUZIX make setup
```

The build uses `git archive` of the pinned commit, not the upstream working tree. The internal build target remains `rcbus-6809`; the patched platform name is `rcbus-6309`.

Other commands: `make test-toolchain` checks the cross tools; `make shell` opens a container shell.

## Build outputs

```sh
OUT="output/$(cat output/latest)"
ls -lh "$OUT"
```

| File | Size | Purpose |
|---|---:|---|
| `boot-v02-512k.bin` | 512 KiB | Boot Flash image |
| `boot-v02-16k.bin` | 16 KiB | Base boot ROM |
| `diag-v10-512k.bin` | 512 KiB | Diagnostic Flash image |
| `diag-v10-16k.bin` | 16 KiB | Base diagnostic ROM |
| `cf-image.img` | 17 MiB | Bootable CF image |
| `fuzix.img` | 52 KiB | Kernel image |
| `rootfs.img` | 16 MiB | Root filesystem |
| `fuzix.map`, `*.lst` | — | Debugging information |
| `SHA256SUMS`, `build.log` | — | Integrity and build records |

## Installation and boot

1. Program `boot-v02-512k.bin` into the SST39SF040 Flash device and verify it with the programmer.
2. Write `cf-image.img` to a CF card as a **raw whole-device image**, not as a file on an existing filesystem. A known-good 256 MB CF card is recommended.
3. Verify the written data by reading it back. Install the Flash and CF card with power off.
4. Connect a serial terminal to UART A at **115200 bps, 8 data bits, no parity, 1 stop bit, no flow control**.
5. Power on. The loader verifies the kernel and starts FUZIX automatically. Enter the date/time when prompted, then log in as `root` (the supplied test filesystem has an empty root password).

> **Warning:** Writing the CF image overwrites its partition table and first 17 MiB. Back up existing data and positively identify the removable device before writing. No build command writes directly to physical disks. Set a root password before exposing the console to untrusted users.

Use `diag-v10-512k.bin` instead of the boot ROM when running hardware diagnostics. See [diagnostic instructions](diagnostic/README.md).

### Example boot log (hardware-tested Port v0.5)

```text
RCBus-6309 FUZIX Boot v0.2
CF 8-bit LBA28 OK. Load: ....
LOAD OK. Verify: ....
VERIFY OK (53248 bytes)
MAGIC 6809 OK. Stub OK.
Starting FUZIX...
FUZIX version 0.5
...
512KiB total RAM, 464KiB available to processes (16 processes max)
Enabling interrupts ... ok.
IDE drive 0: hda: hda1
SD drive 0: no card found
Mounting root fs (root_dev=1, ro): OK
Starting /init
...
login: root
Welcome to FUZIX.
#
```

`SD drive 0: no card found` is expected when SD hardware is absent. Without an RTC, date and time must be entered at boot. The loader skips the former G-key prompt; the kernel defaults to `hda1` and can request a boot device if mounting fails.

### Real-hardware console

<p align="center">
  <img src="images/FUZIX_screen.png" width="75%" alt="FUZIX 0.5 serial console on RCBus-6309">
</p>
<p align="center"><em>FUZIX 0.5 running on RCBus-6309 (December 12, 2026).</em></p>

This screenshot documents the earlier working system, not the 4 MHz benchmark or the exact CF image build.

### Experimental 4 MHz operation (2026-12-13)

With a 16 MHz oscillator, the CPU E/Q clock is 4 MHz, 33.3% above the standard 3 MHz configuration. FUZIX booted and the following read-only test completed successfully:

```text
# uptime
 20:51:38 up 00:01, 1 user, load average: 0.75 0.92 0.96
# time dd if=/dev/hda1 of=/dev/null bs=512 count=4096
0+4096 records in
0+4096 records out

real       22.0
user        0.6
sys        20.5
#
```

| Measurement | Result |
|---|---:|
| Data requested and read | 2 MiB (4096 × 512 bytes) |
| Elapsed time | 22.0 s |
| Effective read throughput | 93.1 KiB/s |
| User / system CPU time | 0.6 / 20.5 s |

This is an OS-level read benchmark to `/dev/null`, not a raw CF bus-speed measurement or a data-integrity comparison. The test does not establish long-term stability, a complete diagnostic pass at 4 MHz, or the exact rc1 CF image identity. A 3 MHz comparison has not yet been measured. Operation above the CPU rating is not guaranteed; 3 MHz remains the recommended standard configuration.

## CF disk layout

All sectors are 512 bytes. The FUZIX filesystem is big-endian; the MBR uses standard little-endian LBA fields.

| LBA range | Contents |
|---|---|
| 0 | MBR and partition table |
| 1 | Reserved |
| 2–105 | FUZIX kernel (104 sectors) |
| 106–2047 | Reserved |
| 2048–34815 | `hda1`, 16 MiB root filesystem, `isize=256` |

The image occupies 17 MiB; the remainder of the tested 256 MB CF card is unallocated. The fixed layout must agree with the boot ROM.

## Porting approach

Upstream FUZIX is pinned to commit `776bfc942c0ce3f5b86e4c48848d154a60ff1cb6`.

| Patch (application order) | Purpose |
|---|---|
| `port-v01-uart.patch` | Set initial UART speed to 115200 bps |
| `port-v02-vdp-timer.patch` | Replace MC6840 timer handling with VDP VBlank processing |
| `port-v05-autoboot.patch` | Default to hda1, probe IDE master only, remove timer diagnostics and change platform display name |

The boot ROM is maintained separately. The original memory manager, filesystem, process manager and standard userland are retained. SD and RTC code is not removed.

## Repository layout

```text
bootrom/       Boot loader source
config/        Pinned build settings and disk layout
diagnostic/    Diagnostic ROM source and tools
docker/        Cross-toolchain container definition
patches/       Ordered FUZIX patches
scripts/       Source setup, build and verification scripts
docs/history/  Development records
tests/reference/ Reference artifacts and test information
images/        Real-hardware console screenshot
FUZIX/         Upstream checkout (local; ignored by Git)
output/        Build artifacts (local; ignored by Git)
release/       Release archives (local; ignored by Git)
```

## Verification and reproducibility

The release-candidate build reproduces these hardware-tested artifacts exactly (SHA-256):

```text
ce3f3427b94e430ae57c759ed615facc502acc75f88a76488e5d66f5b38c7b49  fuzix.img
5c20d3cb5dd27973ad2590e347e2d98900a2d72625e270ac5941ed2bc7ea8bce  boot-v02-512k.bin
```

This is evidence of kernel and ROM reproducibility, not a guarantee of bit-identical builds for all files or future environments. Debian tags, APT dependencies and filesystem timestamps are not fully pinned. Source download hashes are recorded but not checked against pre-established expected values. The Docker base can be pinned using `BASE_IMAGE`.

For long-term recovery, retain a copy of the project sources, a Git bundle of FUZIX and the built Docker image (`docker save`). Keep these separate from the public source repository unless redistribution rights are verified.

## Roadmap

- Complete v1.0-rc1 hardware regression testing and finalize v1.0.
- Extended diagnostics and stability testing at 4 MHz, and comparison with 3 MHz.
- Support a second serial terminal and serial file transfer.
- Test SD and RTC hardware when available.
- Explore TMS9918A console output alongside timer operation.
- Consider HD63C09E native mode and a separate upstream platform target.

## License

This repository is a multi-license project.

- Independently developed project code and documentation for which the maintainer holds the necessary rights are licensed under the MIT License; third-party and FUZIX-derived material is excluded.
- FUZIX kernel port modifications are licensed under the GNU General Public License version 2.
- Third-party components retain their original licenses.

See [LICENSE](LICENSE) and [THIRD_PARTY.md](THIRD_PARTY.md) for details.

## Acknowledgements

Many thanks to Alan Cox (EtchedPixels) and all FUZIX contributors for developing and maintaining FUZIX.

This project would not have been possible without their work.
