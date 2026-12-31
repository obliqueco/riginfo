#!/bin/sh
# Download the release for this host via the authenticated GitHub CLI.
set -eu
repo=TheoSlater/riginfo
dest=${RIGINFO_BIN_DIR:-"$HOME/.local/bin"}
case "$(uname -s)/$(uname -m)" in
  Darwin/arm64) platform=macos-arm64 ;;
  Linux/aarch64|Linux/arm64) platform=linux-arm64 ;;
  Linux/x86_64) platform=linux-x86_64 ;;
  *) echo "Unsupported host. Use Apple Silicon macOS or 64-bit ARM/x86 Linux with glibc." >&2; exit 1 ;;
esac
command -v gh >/dev/null || { echo 'Install gh and run gh auth login first.' >&2; exit 1; }
tag=${RIGINFO_VERSION:-$(gh release view --repo "$repo" --json tagName --jq .tagName)}
printf '%s\n' "$tag" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$' || { echo "Invalid release tag" >&2; exit 1; }
archive=riginfo-$platform.tar.gz
tmp=$(mktemp -d)
stage=
cleanup() {
  rm -rf "$tmp"
  if [ -n "$stage" ]; then rm -f "$stage"; fi
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM
gh release download "$tag" --repo "$repo" --dir "$tmp" -p "$archive" -p SHA256SUMS
(
  cd "$tmp"
  awk -v file="$archive" '$2 == file {print; found++} END {exit found != 1}' SHA256SUMS > selected
  if command -v sha256sum >/dev/null; then sha256sum -c selected
  else shasum -a 256 -c selected; fi
  tar xzf "$archive" riginfo
  ./riginfo --version | grep -Fx "riginfo ${tag#v}"
)
mkdir -p "$dest"
if [ -L "$dest/riginfo" ] || [ -d "$dest/riginfo" ]; then
  echo "Refusing to replace a link or directory at $dest/riginfo" >&2; exit 1
fi
stage=$(mktemp "$dest/.riginfo.XXXXXXXX")
install -m 755 "$tmp/riginfo" "$stage"
mv -f "$stage" "$dest/riginfo"
printf 'Installed %s at %s/riginfo\n' "$tag" "$dest"
case ":${PATH:-}:" in *":$dest:"*) ;; *) printf 'Add %s to PATH to run riginfo anywhere.\n' "$dest" ;; esac
