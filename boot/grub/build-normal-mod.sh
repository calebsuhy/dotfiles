#!/bin/bash
# Rebuilds the boot menu's Left/Right arrow-key fix for the GRUB that is
# installed now. Needed only after a grub package update followed by
# `grub-install`, or when install.sh says the saved module doesn't fit.
#
# What it does: downloads the same GRUB source Arch builds from, applies
# menu-left-right.patch (Left = previous entry, Right = next entry, Right no
# longer boots), builds only the menu module (normal.mod), checks it connects
# to the rest of GRUB exactly like the stock one, and saves it next to this
# script. Nothing outside this folder is changed; the last line prints the
# one sudo command that puts it in place.
#
# Run: bash ~/dotfiles/boot/grub/build-normal-mod.sh   (no sudo)
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
stock=/usr/lib/grub/x86_64-efi/normal.mod
die() { echo "error: $*" >&2; exit 1; }

# The module's links to the rest of GRUB: what it uses, what it offers.
links() { nm -u "$1" | sort; nm -g --defined-only "$1" | awk '{print $3}' | sort; }

ver="$(pacman -Q grub | awk '{print $2}')"   # e.g. 2:2.16-1
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
echo "Building for grub $ver in $work"

# Arch's build recipe for exactly this version (tag 2-2.16-1 for 2:2.16-1).
git clone -q --depth 1 --branch "${ver/:/-}" \
  https://gitlab.archlinux.org/archlinux/packaging/packages/grub.git "$work/pkg"
val() { grep -m1 "^$1=" "$work/pkg/PKGBUILD" | cut -d= -f2 | tr -d "'\""; }
pkgver="$(val _pkgver)"; pkgver="${pkgver/-/}"
unifont="$(val _unifont_ver)"
# b2sums are listed in source order: 3rd = GRUB tarball, 5th = unifont.
sums=($(sed -n '/^b2sums=(/,/)/p' "$work/pkg/PKGBUILD" | grep -o "'[0-9a-fA-FSKIP]*'" | tr -d "'"))

curl -fsSL -o "$work/grub.tar.xz" \
  "https://gitlab.freedesktop.org/api/v4/projects/26558/packages/generic/source-assets/grub-$pkgver/grub-$pkgver.tar.xz"
curl -fsSL -o "$work/unifont.bdf.gz" \
  "https://ftp.gnu.org/gnu/unifont/unifont-$unifont/unifont-$unifont.bdf.gz"
[[ "$(b2sum "$work/grub.tar.xz" | cut -d' ' -f1)" == "${sums[2]}" ]] || die "GRUB source checksum doesn't match Arch's"
[[ "$(b2sum "$work/unifont.bdf.gz" | cut -d' ' -f1)" == "${sums[4]}" ]] || die "unifont checksum doesn't match Arch's"

tar -xJf "$work/grub.tar.xz" -C "$work"
src="$work/grub-$pkgver"
gzip -cd "$work/unifont.bdf.gz" > "$src/unifont.bdf"   # character widths, as Arch does
patch -d "$src" -p1 < "$here/menu-left-right.patch"

unset CFLAGS CXXFLAGS LDFLAGS
(cd "$src" && ./configure PACKAGE_VERSION="$ver" --prefix=/usr --sbindir=/usr/bin \
  --sysconfdir=/etc --program-prefix="" --with-bootdir=boot --with-grubdir=grub \
  --enable-boot-time --enable-cache-stats --with-platform=efi --target=x86_64 >/dev/null)
make -s -C "$src" -j"$(nproc)" ascii.h widthspec.h >/dev/null
make -s -C "$src/grub-core" -j"$(nproc)" normal.mod >/dev/null

cmp -s <(links "$src/grub-core/normal.mod") <(links "$stock") \
  || die "the new module doesn't line up with the installed GRUB; not saving it"
mkdir -p "$here/x86_64-efi"
cp "$src/grub-core/normal.mod" "$here/x86_64-efi/normal.mod"
echo "Saved $here/x86_64-efi/normal.mod"
echo "Put it in place with: sudo cp $here/x86_64-efi/normal.mod /boot/grub/x86_64-efi/normal.mod"
