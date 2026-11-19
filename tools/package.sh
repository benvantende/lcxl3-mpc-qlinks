#!/bin/sh
# Makes the ready-to-use zip that is attached to each release.
# Usage (from the repository root): sh tools/package.sh 1.0.0
set -e
V="${1:?version, for example 1.0.0}"
N="lcxl3-mpc-qlinks-$V"
rm -rf "build/$N" "build/$N.zip"; mkdir -p "build/$N"
cp -r dist "build/$N/scripts"
cp -r modes README.md LICENSE CHANGELOG.md "build/$N/"
mkdir -p "build/$N/docs" && cp docs/*.md "build/$N/docs/"
(cd build && zip -qr "$N.zip" "$N")
echo "build/$N.zip"
