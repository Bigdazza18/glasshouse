#!/bin/sh
# Run only the compatibility predicate, with recorded fields and no TV commands.
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
sed -n '/^compatible() {/,/^}/p' control | sed "s|/etc/os-release|$tmp/release|; s/luna-send /mock /" > "$tmp/check"
mock() { printf '%s\n' "$reply"; }
# shellcheck disable=SC1091
. "$tmp/check"
echo 'VERSION_ID="5.6.2"' > "$tmp/release"
valid='{"modelName":"OLED55CX6LA","firmwareVersion":"04.64.00","boardType":"O20_DVB_EU","sdkVersion":"5.6.2","returnValue":true}'
reply=$valid
compatible
for field in OLED55CX6LA 04.64.00 O20_DVB_EU 5.6.2 true; do
    reply=$(echo "$valid" | sed "s/$field/null/")
    if compatible; then exit 1; fi
done
reply=$valid
echo 'VERSION_ID="5.6.3"' > "$tmp/release"
if compatible; then exit 1; fi
