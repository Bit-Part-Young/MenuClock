#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

app=build/MenuClock.app
version=$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
codesign --verify --strict "$app"
image="build/MenuClock-$version.dmg"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
ditto "$app" "$stage/MenuClock.app"
ln -s /Applications "$stage/Applications"
hdiutil create -volname MenuClock -srcfolder "$stage" -fs HFS+ -format UDZO -ov "$image"
hdiutil verify "$image"
