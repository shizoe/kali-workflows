#!/usr/bin/env bash
# usage: native-symbols.sh <bundle.aab> <out dir>
#
# Collects native libraries from an Android App Bundle as <abi>/<library>.so so Google Play receives matching
# build IDs and exported symbol names when prebuilt AndroidX/third-party .so files have stripped tables.
# Leaves <out dir> absent if the bundle already contains debug symbols or has no native code.
set -euo pipefail
aab=$1 out=$2

names=$(unzip -Z1 "$aab")
if grep -q '^BUNDLE-METADATA/com.android.tools.build.debugsymbols/' <<< "$names"; then
  echo "The bundle already carries its native debug symbols."
  exit 0
fi
if ! grep -q '^base/lib/.*\.so$' <<< "$names"; then
  echo "The bundle has no native code."
  exit 0
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
unzip -q "$aab" 'base/lib/*/*.so' -d "$tmp"
rm -rf "$out"
mv "$tmp/base/lib" "$out"
echo "Native libraries for Google Play:"
(cd "$out" && find . -name '*.so' | sort)
