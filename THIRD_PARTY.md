# Third-party components

RCBus-6309-FUZIX is an independent port, not an official upstream release.
Thanks to Alan Cox (EtchedPixels) and all FUZIX contributors.

## FUZIX

- Upstream: https://codeberg.org/EtchedPixels/FUZIX
- Historical repository: https://github.com/EtchedPixels/FUZIX
- Pinned revision: `776bfc942c0ce3f5b86e4c48848d154a60ff1cb6`
- [Kernel/COPYING](https://github.com/EtchedPixels/FUZIX/blob/776bfc942c0ce3f5b86e4c48848d154a60ff1cb6/Kernel/COPYING): GNU GPL v2.
- [Library/COPYING](https://github.com/EtchedPixels/FUZIX/blob/776bfc942c0ce3f5b86e4c48848d154a60ff1cb6/Library/COPYING): GNU LGPL v2.1 except where otherwise indicated.
- Applications, standalone utilities and other files: consult their individual upstream notices. No single license is asserted for all FUZIX components.

Upstream copyright notices remain in effect. Preserve the original notices,
license texts and attribution when distributing source or binaries.

## Build dependencies

| Component | Version / revision | Source and licensing |
|---|---|---|
| LWTOOLS | 4.26 / `5fd002162beb` | https://www.lwtools.ca/hg/ — consult upstream COPYING and file notices, including extra/ |
| GCC6809 patch | `gcc6809lw-4.6.4-11.patch` | LWTOOLS extra/ — retain its original notices |
| GCC and libgcc | 4.6.4 | https://ftp.gnu.org/gnu/gcc/gcc-4.6.4/ — consult GCC license files and applicable runtime exceptions |
| Debian host packages | Debian 12, amd64 | https://www.debian.org/ — individual package licenses |

The project MIT license does not relicense any of these dependencies.

## Distribution policy

Initially distribute reviewed project sources, patches, build instructions and original project documentation/screenshots. The upstream checkout, generated outputs and local release archives are excluded from Git. The `make release` target is for local packaging; do not upload its archives as release assets before the applicable licensing review.
Do not publish prebuilt CF images, FUZIX binaries, source bundles or container
archives until the applicable redistribution obligations have been checked.
For GPL binaries provide corresponding source and build/install scripts in
accordance with the applicable GPL terms. For LGPL-linked executables satisfy
applicable source, notice and relinking requirements. Retain individual
application licenses, attribution and notices. A link to upstream alone is
not assumed to satisfy these obligations.

## License texts

- [GNU GPL v2](LICENSES/GPL-2.0.txt)
- [GNU LGPL v2.1](LICENSES/LGPL-2.1.txt)
- [MIT (original project material only)](LICENSES/MIT.txt)

This inventory is not a complete audit of every upstream application,
third-party dependency, or binary in the generated disk image.
