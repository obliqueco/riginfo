#!/bin/sh
set -eu
name=$(awk -F'"' '/^    name:/ {print $2}' package.blood)
version=$(awk -F'"' '/^    version:/ {print $2}' package.blood)
if [ "${GITHUB_REF_TYPE:-}" = tag ] && [ "$GITHUB_REF_NAME" != "v$version" ]; then
  echo "Release tag must match package.blood (v$version)" >&2
  exit 1
fi
blood pkg fetch
blood check --frozen
blood test --release --frozen
blood lint --frozen
export BLOOD_CPU=generic
blood build --frozen --release -o "$name"
"./$name" --version | grep -Fx "$name $version"
"./$name" --no-config --json --modules os,cpu,memory | python3 -c '
import json, sys
data = json.load(sys.stdin)
assert list(data) == ["os", "cpu", "memory"]
assert all(v and v != "unknown" for v in data.values()), data'
mkdir -p dist
tar czf "dist/$name-$1.tar.gz" "$name" README.md GUIDE.md LOGOS.md examples brand
