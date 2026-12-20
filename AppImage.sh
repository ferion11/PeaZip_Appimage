#!/bin/bash

set -eu

ARCH=$(uname -m)
VERSION=$(pacman -Q peazip | awk '{print $2; exit}')
export ARCH VERSION

# Pinned to https://github.com/pkgforge-dev/Anylinux-AppImages/commit/fe3fd90c8199206bec3e83ab154928835cb56930
# Update both the commit in the URLs and the checksums when bumping.
ANYLINUX_TOOLS_COMMIT=fe3fd90c8199206bec3e83ab154928835cb56930
SHARUN_URL="https://raw.githubusercontent.com/pkgforge-dev/Anylinux-AppImages/$ANYLINUX_TOOLS_COMMIT/useful-tools/quick-sharun.sh"
SHARUN_SHA256="8018db1f62c661c54be2aedef58af0573190ad6c96595ab1d48a57b49537fc87"
DEBLOATED_PKGS_URL="https://raw.githubusercontent.com/pkgforge-dev/Anylinux-AppImages/$ANYLINUX_TOOLS_COMMIT/useful-tools/get-debloated-pkgs.sh"
DEBLOATED_PKGS_SHA256="ed6040110f3c5793be0cb577dc60f2922c90a32ba7e108e37cc1aa0e49fed43b"

export OUTPATH=./dist
export ADD_HOOKS="self-updater.bg.hook"
GITHUB_REPOSITORY=${GITHUB_REPOSITORY:-ferion11/PeaZip_Appimage}
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|last-master|*$ARCH.AppImage.zsync"
export UPDATE_INFO="$UPINFO"
export ICON=/usr/share/icons/hicolor/scalable/apps/peazip.svg
export DESKTOP=/usr/share/applications/peazip.desktop

# Remove leftovers
rm -rf AppDir dist

# Add libraries
wget --retry-connrefused --tries=30 "$SHARUN_URL" -O ./quick-sharun
wget --retry-connrefused --tries=30 "$DEBLOATED_PKGS_URL" -O ./get-debloated-pkgs
printf '%s  %s\n' "$SHARUN_SHA256" ./quick-sharun | sha256sum -c -
printf '%s  %s\n' "$DEBLOATED_PKGS_SHA256" ./get-debloated-pkgs | sha256sum -c -
chmod +x ./quick-sharun ./get-debloated-pkgs

# Debloated packages
./get-debloated-pkgs --add-common --prefer-nano

# Deploy dependencies
./quick-sharun \
	/usr/bin/pea \
	/usr/bin/peazip \
	/usr/bin/zenity \
	/usr/share/peazip \
	/usr/share/peazip/lang \
	/usr/share/peazip/themes \
	/usr/lib/xfce4/thunar-archive-plugin

# Deploy hooks and desktop files
cp -f ./hooks/*.hook ./AppDir/bin/
cp /usr/share/applications/peazip-*.desktop ./AppDir/share/

# Deploy icons
for size in 256x256 48x48; do
	mkdir -p "./AppDir/share/icons/hicolor/$size/apps"
	cp -v /usr/share/icons/hicolor/"$size"/apps/peazip_*.png \
		"./AppDir/share/icons/hicolor/$size/apps/"
done

# Turn AppDir into AppImage
./quick-sharun --make-appimage
