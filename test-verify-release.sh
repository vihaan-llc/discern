#!/usr/bin/env bash
# Run against a complete, previously verified download directory.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
tag=$1
dir=$(cd "$2" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
file=discern-$tag-linux-x64.record
cd "$tmp"
ln -s "$dir/discern-$tag-linux-x64.tar.gz" .
cp "$dir"/{SHA256SUMS,SHA256SUMS.sig,"discern-$tag-public.pem","$file"} .
cat >curl <<'END'
#!/usr/bin/env bash
touch lookup
case ${STUB:-} in
  ok) echo "<!-- $(cat signed) -->" ;;
  duplicate) printf '<!-- %s -->\n' "$(cat signed)" "$(cat signed)" ;;
  *) exit 7 ;;
esac
END
chmod +x curl
export PATH="$tmp:$PATH"
verify() { bash "$here/verify-release.sh" "$@" "$tag" .; }
reject() {
  local code=$1 reason=$2 rc=0
  shift 2
  verify "$@" >message 2>&1 || rc=$?
  [[ $rc == "$code" ]] && grep -Fq "$reason" message || { cat message; exit 1; }
}
verify --offline
verify
mv "$file" signed
reject 3 'Missing' --offline
test ! -e lookup
reject 3 'GitHub lookup failed'
test -e lookup
export STUB=ok
verify
export STUB=duplicate
reject 1 'duplicate'
rm lookup
cp signed "$file"
sed -i -E 's/ [a-f0-9]{64} / 0000000000000000000000000000000000000000000000000000000000000000 /' "$file"
reject 1 'Invalid publication signature'
cat signed signed >"$file"
reject 1 'Malformed'
test ! -e lookup
cp signed "$file"
echo altered >> SHA256SUMS
reject 1 'checksum signature' --offline
echo 'Offline, fallback, unavailable lookup and tamper tests passed.'
