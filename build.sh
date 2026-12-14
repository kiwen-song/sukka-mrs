#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
version=v1.19.35
digest=9380a643f794c115f4ac25ee6a78267e88992290222dea2b3e3523ae5e622ccb
source_url=https://ruleset-mirror.skk.moe/Clash/domainset/reject.txt
release=https://github.com/MetaCubeX/mihomo/releases/download
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

fetch() {
  curl --proto '=https' --proto-redir '=https' --fail --silent --show-error --location \
    --connect-timeout 15 --max-time 90 --retry 3 --max-filesize 50000000 "$1" -o "$2"
}

fetch "$release/$version/mihomo-linux-amd64-v1-$version.gz" "$work/core.gz"
echo "$digest  $work/core.gz" | sha256sum --check -
gzip -dc "$work/core.gz" > "$work/mihomo"
chmod 700 "$work/mihomo"
fetch "$source_url" "$work/reject.txt"

# Retain the source header and license, but compare only domain entries.
grep -Fxq "# Sukka's Ruleset - Reject Base" "$work/reject.txt"
grep -Fxq '# License: AGPL 3.0' "$work/reject.txt"
count=$(awk '/^# Size: [0-9]+$/ {print $3}' "$work/reject.txt")
[[ $count =~ ^[0-9]+$ && $count -ge 100000 ]] || { echo 'Unexpected domain count' >&2; exit 1; }
awk 'NF && !/^#/ { print }' "$work/reject.txt" | sort > "$work/expected"
test "$(wc -l < "$work/expected")" -eq "$count"
"$work/mihomo" convert-ruleset domain text "$work/reject.txt" "$work/reject.mrs"
"$work/mihomo" convert-ruleset domain mrs "$work/reject.mrs" "$work/roundtrip.txt"
sort "$work/roundtrip.txt" > "$work/actual"
cmp "$work/expected" "$work/actual"

mkdir -p dist
cp "$work/reject.txt" "$work/reject.mrs" dist/
cp LICENSE dist/
printf 'Sukka Ruleset — Reject Base\nSource: %s\nConverted with Mihomo %s\nDomains: %s\n' "$source_url" "$version" "$count" > dist/NOTICE
(cd dist && sha256sum reject.mrs reject.txt LICENSE NOTICE > SHA256SUMS && sha256sum --check SHA256SUMS)
echo "Verified $count domains"
