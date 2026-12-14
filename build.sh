#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
version=v1.19.35
digest=9380a643f794c115f4ac25ee6a78267e88992290222dea2b3e3523ae5e622ccb
sing_version=1.14.9
sing_digest=24cadd90f6907ea0c5786a7dd61a3bfc1aa6b6fd0c4455fcf8737b57f6018f33
sing_release=https://github.com/SagerNet/sing-box/releases/download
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

fetch "$sing_release/v$sing_version/sing-box-$sing_version-linux-amd64.tar.gz" "$work/sing-box.tar.gz"
echo "$sing_digest  $work/sing-box.tar.gz" | sha256sum --check -
tar -xzf "$work/sing-box.tar.gz" -C "$work" --strip-components=1 "sing-box-$sing_version-linux-amd64/sing-box"
python3 - "$work" <<'PY'
import json
from pathlib import Path
import subprocess
import sys

work = Path(sys.argv[1])
domains, suffixes = [], []
for entry in (work / 'expected').read_text().splitlines():
    if entry.startswith('+.'):
        suffixes.append(entry[2:])
    else:
        domains.append(entry)
rule = {'domain': domains, 'domain_suffix': suffixes}
(work / 'reject.json').write_text(json.dumps({'version': 3, 'rules': [rule]}))
for action, source, output in [('compile', 'reject.json', 'reject.srs'),
                               ('decompile', 'reject.srs', 'roundtrip.json')]:
    subprocess.run(['./sing-box', 'rule-set', action, source, '-o', output], cwd=work, check=True)
restored = json.loads((work / 'roundtrip.json').read_text())['rules']
if len(restored) != 1 or {k: sorted(v) for k, v in restored[0].items()} != rule:
    sys.exit('SRS round-trip mismatch')
PY

mkdir -p dist
cp "$work/reject.txt" "$work/reject.mrs" "$work/reject.srs" dist/
cp LICENSE dist/
printf 'Sukka Ruleset — Reject Base\nSource: %s\nConverted with Mihomo %s and sing-box %s\nDomains: %s\n' "$source_url" "$version" "$sing_version" "$count" > dist/NOTICE
(cd dist && sha256sum reject.mrs reject.srs reject.txt LICENSE NOTICE > SHA256SUMS && sha256sum --check SHA256SUMS)
echo "Verified $count domains"
