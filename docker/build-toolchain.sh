#!/bin/bash
set -euo pipefail
jobs=${1:-4}
[[ $jobs =~ ^[1-9][0-9]*$ ]] || exit 2
prefix=/opt/6809
rev=5fd002162beb
src=$(mktemp -d /tmp/6809-build.XXXXXX)
trap 'rm -rf "$src"' EXIT
export PATH="$prefix/bin:$PATH"
mkdir -p "$prefix/bin" "$prefix/share/build-info"
cd "$src"
hg clone -r "$rev" https://www.lwtools.ca/hg/ lwtools
cd lwtools
hg log -r . --template '{node}\n' > "$prefix/share/build-info/LWTOOLS_REVISION.txt"
make -j"$jobs"
for tool in lwasm lwlink lwar; do
    install -m 755 "$tool/$tool" "$prefix/bin/$tool"
done
for tool in as ld ar; do
    install -m 755 "extra/$tool" "$prefix/bin/m6809-unknown-$tool"
done
for tool in nm objdump ranlib strip; do
    ln -sf /usr/bin/true "$prefix/bin/m6809-unknown-$tool"
done
patchfile="$src/lwtools/extra/gcc6809lw-4.6.4-11.patch"
sha256sum "$patchfile" | sed "s|$src/lwtools/extra/||" > "$prefix/share/build-info/GCC_PATCH_SHA256.txt"
cd "$src"
curl -fL --retry 3 -o gcc-4.6.4.tar.bz2 https://ftp.gnu.org/gnu/gcc/gcc-4.6.4/gcc-4.6.4.tar.bz2
sha256sum gcc-4.6.4.tar.bz2 > "$prefix/share/build-info/GCC_SOURCE_SHA256.txt"
tar xjf gcc-4.6.4.tar.bz2
cd gcc-4.6.4
patch -p1 --batch --dry-run < "$patchfile"
patch -p1 --batch < "$patchfile"
cd "$src"
mkdir gcc-build-4.6.4
cd gcc-build-4.6.4
../gcc-4.6.4/configure \
    --target=m6809-unknown --program-prefix=m6809-unknown- \
    --prefix="$prefix" --enable-languages=c --enable-obsolete \
    --disable-threads --disable-nls --disable-libssp --disable-multilib \
    --without-headers --with-as="$prefix/bin/m6809-unknown-as" \
    --with-ld="$prefix/bin/m6809-unknown-ld" --with-ar="$prefix/bin/m6809-unknown-ar"
make -j"$jobs" all-gcc MAKEINFO=true
make install-gcc MAKEINFO=true
make -j"$jobs" all-target-libgcc MAKEINFO=true
make install-target-libgcc MAKEINFO=true
{
    uname -m
    gcc --version
    m6809-unknown-gcc --version
    m6809-unknown-gcc -dumpmachine
    lwasm --version
    lwlink --version
    lwar --version
    dpkg-query -W
} > "$prefix/share/build-info/TOOLCHAIN_VERSION.txt"
[[ $(m6809-unknown-gcc -dumpmachine) == m6809-unknown ]]
