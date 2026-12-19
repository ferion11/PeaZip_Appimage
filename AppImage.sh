#!/bin/bash

set -eu

ARCH=$(uname -m)
VERSION=$(pacman -Q peazip | awk '{print $2; exit}')
export ARCH VERSION

SHARUN="https://raw.githubusercontent.com/pkgforge-dev/Anylinux-AppImages/refs/heads/main/useful-tools/quick-sharun.sh"
DEBLOATED_PKGS="https://raw.githubusercontent.com/pkgforge-dev/Anylinux-AppImages/refs/heads/main/useful-tools/get-debloated-pkgs.sh"

export OUTPATH=./dist
export ADD_HOOKS="self-updater.bg.hook"
#export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/scalable/apps/peazip.svg
export DESKTOP=/usr/share/applications/peazip.desktop

# Remove leftovers
rm -rf AppDir dist

# Add libraries
wget --retry-connrefused --tries=30 "$SHARUN" -O ./quick-sharun
wget --retry-connrefused --tries=30 "$DEBLOATED_PKGS" -O ./get-debloated-pkgs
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
