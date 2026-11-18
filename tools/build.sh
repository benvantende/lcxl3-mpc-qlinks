#!/bin/sh
# Builds dist/<name>/autorun.sh from src/<name>.sh with src/lib.sh inserted.
# Run from the repository root: sh tools/build.sh
set -e
for n in install revert check; do
  mkdir -p "dist/$n"
  awk 'FNR==NR { lib = lib $0 "\n"; next } /^#@LIB@$/ { printf "%s", lib; next } { print }' \
    src/lib.sh "src/$n.sh" > "dist/$n/autorun.sh"
  sh -n "dist/$n/autorun.sh"
  echo "built dist/$n/autorun.sh"
done
