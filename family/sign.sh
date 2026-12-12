#!/usr/bin/env bash
# Download the newest unsigned APK built by GitHub Actions and sign it on this laptop.
set -euo pipefail
umask 077
REPO=${REPO:-PersuasivePost/family-vault-android}
KEYS=${KEYS:-$HOME/.config/vault-warden/android}   # keystore + password, never in git
OUT=${OUT:-$HOME/Backups/family-vault-apk}
TOOLS=$(ls -d "${SDK:-$HOME/Android/Sdk}"/build-tools/* | sort -V | tail -1)

run=$(gh api "repos/$REPO/actions/workflows/family-build.yml/runs?branch=family&status=success&per_page=1" -q '.workflow_runs[0].id // empty')
[ -n "$run" ] || { echo "No successful build yet"; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
gh run download "$run" -R "$REPO" -n family-vault-unsigned -D "$tmp"
(cd "$tmp" && sha256sum -c SHA256SUMS)
mkdir -p "$OUT"
"$TOOLS/zipalign" -f -P 16 4 "$tmp/family-vault-unsigned.apk" "$tmp/aligned.apk"
version=$("$TOOLS/aapt2" dump badging "$tmp/aligned.apk" | sed -n "s/.*versionName='\([^']*\)'.*/\1/p" | head -1)
apk="$OUT/family-vault-$version-$run.apk"
"$TOOLS/apksigner" sign --ks "$KEYS/family-vault.jks" --ks-key-alias family-vault \
  --ks-pass "file:$KEYS/keystore-password.txt" --out "$apk" "$tmp/aligned.apk"
"$TOOLS/apksigner" verify --print-certs "$apk" | grep -i 'SHA-256' | head -1
echo "$apk"
