#!/bin/sh
# Run only after the entire installer has arrived, including when piped to sh.
set -eu

download() {
  curl -qfsSL --proto '=https' --proto-redir '=https' --retry 3 --connect-timeout 15 --max-time 120 "$@"
}

cleanup() {
  rm -rf "$tmp"
  if [ -n "$stage" ]; then rm -f "$stage"; fi
}

main() {
  base=https://github.com/obliqueco/riginfo/releases
  dest=${RIGINFO_BIN_DIR:-"$HOME/.local/bin"}
  case "$(uname -s)/$(uname -m)" in
    Darwin/arm64) platform=macos-arm64 ;;
    Linux/aarch64|Linux/arm64) platform=linux-arm64 ;;
    Linux/x86_64) platform=linux-x86_64 ;;
    *) echo 'Supported platforms: Apple Silicon macOS and glibc Linux on ARM64 or x86-64.' >&2; exit 1 ;;
  esac
  tag=${RIGINFO_VERSION:-}
  if [ -z "$tag" ]; then
    # Resolve once so the archive and its checksum always come from the same release.
    latest=$(download -o /dev/null -w '%{url_effective}' "$base/latest")
    tag=${latest##*/}
  fi
  case "$tag" in *[!v0-9.]*) echo 'Invalid release tag' >&2; exit 1 ;; esac
  printf '%s\n' "$tag" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$' || { echo 'Invalid release tag' >&2; exit 1; }
  archive=riginfo-$platform.tar.gz
  tmp=$(mktemp -d)
  stage=
  trap cleanup EXIT
  trap 'exit 1' HUP INT TERM
  download "$base/download/$tag/$archive" -o "$tmp/$archive"
  download "$base/download/$tag/SHA256SUMS" -o "$tmp/SHA256SUMS"
  (
    cd "$tmp"
    awk -v file="$archive" '$2 == file {print $1 "  " file; found++} END {exit found != 1}' SHA256SUMS > selected
    if command -v sha256sum >/dev/null; then sha256sum -c selected
    else shasum -a 256 -c selected; fi
    tar xzf "$archive" riginfo
    ./riginfo --version | grep -Fx "riginfo ${tag#v}"
  )
  mkdir -p "$dest"
  if [ -L "$dest/riginfo" ] || [ -d "$dest/riginfo" ]; then
    echo "Refusing to replace a link or directory at $dest/riginfo" >&2
    exit 1
  fi
  stage=$(mktemp "$dest/.riginfo.XXXXXXXX")
  install -m 755 "$tmp/riginfo" "$stage"
  mv -f "$stage" "$dest/riginfo"
  printf 'Installed %s at %s/riginfo\n' "$tag" "$dest"
  case ":${PATH:-}:" in
    *":$dest:"*) ;;
    *) printf 'Add %s to PATH to run riginfo anywhere.\n' "$dest" ;;
  esac
}

main
