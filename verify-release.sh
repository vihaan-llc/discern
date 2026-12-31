#!/usr/bin/env bash
# Review this script and compare the long-term fingerprint with your trusted
# copy from https://discern-mcp.com/security before using it.
set -euo pipefail
export LC_ALL=C
authority=cbe79f60cdb4296e682105c85fe1358bf9a3000ad8a88be6d56d3cf3d57ee9a3
root=$(cd "$(dirname "$0")" && pwd)/keys/site-v1-public.pem
offline=false
if [[ ${1:-} == --offline ]]; then offline=true; shift; fi
tag=${1:-}
[[ $# == 2 && $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+(-preview\.[0-9]+)?$ ]] ||
  { echo 'Usage: bash verify-release.sh [--offline] TAG DOWNLOAD_DIRECTORY' >&2; exit 2; }
cd -- "$2"
fingerprint() { openssl pkey -pubin -in "$1" -outform DER | sha256sum | cut -d' ' -f1; }
fail() { echo "Verification failed for $tag. $1" >&2; exit 1; }
unavailable() { echo "Verification incomplete for $tag. $1" >&2; exit 3; }
[[ $(fingerprint "$root") == "$authority" ]] || fail 'Unexpected publication key.'
file="discern-$tag-linux-x64.record"
if [[ -e $file || -L $file ]]; then
  [[ -f $file && -r $file ]] || unavailable "Cannot read $file."
  record=$(head -c 1024 -- "$file")
  printf '%s\n' "$record" | cmp -s - "$file" || fail 'Malformed local release record.'
elif "$offline"; then
  unavailable "Missing $file. Copy it from the release and retry offline."
else
  response=$(curl -fsSL --proto '=https' --connect-timeout 10 --max-time 30 \
    "https://api.github.com/repos/vihaan-llc/discern/releases/tags/$tag") ||
    unavailable "GitHub lookup failed. Copy $file from the release and retry with --offline."
  record=$(printf '%s' "$response" | grep -Eo '<!-- discern-linux-v1 [^>]* -->') ||
    unavailable 'No signed release record in the GitHub response.'
  record=${record#'<!-- '}
  record=${record%' -->'}
fi
pattern='^(discern-linux-v1 ([v0-9.preview-]+) ([0-9a-f]{64}) ([0-9a-f]{64})) ([A-Za-z0-9+/]{512})$'
[[ $record =~ $pattern ]] || fail 'Malformed or duplicate release record.'
payload=${BASH_REMATCH[1]} version=${BASH_REMATCH[2]} key_hash=${BASH_REMATCH[3]}
archive_hash=${BASH_REMATCH[4]} signature=${BASH_REMATCH[5]}
[[ $version == "$tag" ]] || fail 'The record is for a different release.'
printf '%s' "$payload" | openssl dgst -sha256 -verify "$root" \
  -signature <(printf '%s' "$signature" | openssl base64 -d -A) || fail 'Invalid publication signature.'
key="discern-$tag-public.pem"
archive="discern-$tag-linux-x64.tar.gz"
for item in "$key" SHA256SUMS SHA256SUMS.sig "$archive"; do
  [[ -f $item && -r $item ]] || unavailable "Missing or unreadable $item."
done
[[ $(fingerprint "$key") == "$key_hash" ]] || fail 'Release key fingerprint mismatch.'
openssl dgst -sha256 -verify "$key" -signature SHA256SUMS.sig SHA256SUMS ||
  fail 'Invalid checksum signature.'
printf '%s  %s\n' "$archive_hash" "$archive" | cmp -s - SHA256SUMS ||
  fail 'The signed record and manifest disagree.'
printf '%s  %s\n' "$archive_hash" "$archive" | sha256sum --check - ||
  fail 'Archive checksum mismatch.'
echo "Verified the published Linux archive for $tag"
