# Changelog

## Public-source preparation (2026-12-13)

- Experimental 4 MHz operation with a 16 MHz oscillator: FUZIX boot and a 2 MiB CF read completed in 22.0 s (93.1 KiB/s).
- Standard configuration remains 3 MHz. Extended 4 MHz tests and final rc1 CF image hardware regression remain pending.
- Updated bilingual README files, screenshot and source-only initial distribution policy. No kernel or boot ROM change is implied by this documentation update.

## Earlier development

- v1.0-rc1: build consolidation, no intended OS changes from v0.5.
- v0.5: autoboot, IDE master only, remove diagnostic output, platform display name.
- v0.4: standard userland.
- v0.3: root filesystem.
- v0.2: VDP timer.
- v0.1: UART baud.
