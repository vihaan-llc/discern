#!/usr/bin/env bash
# Run from a reviewed checkout. Compare this long-term fingerprint with
# https://discern-mcp.com/security before trusting a download.
set -euo pipefail
authority=cbe79f60cdb4296e682105c85fe1358bf9a3000ad8a88be6d56d3cf3d57ee9a3
root=$(cd "$(dirname "$0")" && pwd)/keys/site-v1-public.pem
tag=${1:-}
[[ $# == 2 && $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+-preview\.[0-9]+$ ]] ||
  { echo 'Usage: bash verify-release.sh TAG DOWNLOAD_DIRECTORY' >&2; exit 2; }
cd "$2"
fingerprint() { openssl pkey -pubin -in "$1" -outform DER | sha256sum | cut -d' ' -f1; }
fail() { echo "Verification failed for $tag" >&2; exit 1; }
[[ $(fingerprint "$root") == "$authority" ]] || fail
record=$(curl -fsSL --proto '=https' "https://api.github.com/repos/vihaan-llc/discern/releases/tags/$tag" |
  grep -Eo 'discern-linux-v1 v[0-9.preview-]+ [0-9a-f]{64} [0-9a-f]{64} [A-Za-z0-9+/]{512} -->') || fail
[[ $record != *$'\n'* ]] || fail
read -r protocol version key_hash archive_hash signature _ <<<"$record"
[[ $version == "$tag" ]] || fail
printf '%s' "$protocol $version $key_hash $archive_hash" |
  openssl dgst -sha256 -verify "$root" -signature <(printf '%s' "$signature" | openssl base64 -d -A) || fail
key="discern-$tag-public.pem"
archive="discern-$tag-linux-x64.tar.gz"
[[ $(fingerprint "$key") == "$key_hash" ]] || fail
openssl dgst -sha256 -verify "$key" -signature SHA256SUMS.sig SHA256SUMS || fail
[[ $(cat SHA256SUMS) == "$archive_hash  $archive" ]] || fail
printf '%s  %s\n' "$archive_hash" "$archive" | sha256sum --check - || fail
echo "Verified the published Linux archive for $tag"
