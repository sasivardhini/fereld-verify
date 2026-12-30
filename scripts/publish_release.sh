#!/usr/bin/env bash
# Publish the files GitHub built for a release to PyPI, after checking their provenance.
# Usage: scripts/publish_release.sh VERSION
set -euo pipefail
version="${1:?Usage: scripts/publish_release.sh VERSION}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "VERSION must look like 1.14.0" >&2; exit 2; }
repo="sasivardhini/fereld-verify"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
files=("fereld_verify-$version-py3-none-any.whl" "fereld_verify-$version.tar.gz")
gh release download "v$version" --repo "$repo" --dir "$work"
cd "$work"
shasum -a 256 -c SHA256SUMS
for file in "${files[@]}"; do
  gh attestation verify "$file" --repo "$repo" --source-ref "refs/tags/v$version" >/dev/null
  echo "$file: built by GitHub from v$version"
done
uvx twine upload --non-interactive --disable-progress-bar "${files[@]}"
