#!/usr/bin/env bash
# Move the family changes onto a newer upstream release.   ./family/update.sh v2027.1.0-bwpm
# With no argument: list the newest password manager releases.
set -euo pipefail
cd "$(dirname "$0")/.."
git remote get-url upstream >/dev/null 2>&1 || git remote add upstream https://github.com/bitwarden/android
git fetch -q --tags upstream
current=$(git describe --tags --abbrev=0 --match 'v*-bwpm')
if [ $# -eq 0 ]; then
  echo "On: $current. Newest upstream:"
  git tag -l 'v*-bwpm' --sort=-v:refname | head -3
  exit 0
fi
new=$1
version=${new#v}; version=${version%-bwpm}
[ -z "$(git status --porcelain)" ] || { echo "Commit or undo your changes first."; exit 1; }
git switch family
git tag "family-before-$version"          # undo: git reset --hard family-before-<version>
git rebase --onto "$new" "$current" family
sed -i "s/^  VERSION_NAME: \"[^\"]*\"/  VERSION_NAME: \"$version\"/" .github/workflows/family-build.yml
git commit -qam "Build $version"
git diff --stat "$new"..family
echo "Check the list above only shows family files. Then: git push --force-with-lease origin family"
