#!/bin/sh
# Install a verified Blood toolchain in the ephemeral CI runner directory.
set -eu
case "$1" in
  linux-arm64) digest=5dfb7513c951b806aa32caf6c2bfedefd07e509571634624f5f27062ad219870 ;;
  linux-x86_64) digest=48d8559540831112ae35d5699db990eec5176566eee8e3ac29505fd34e62c1e6 ;;
  macos-arm64) digest=d057a989731a975d68da322a5cee546b72dff5a0553ae9a7df0bf3cdbe2bf028 ;;
  *) exit 2 ;;
esac
cd "${RUNNER_TEMP:?}"
curl -fsSL --retry 3 --max-time 240 -o blood.tar.gz \
  "https://github.com/anomalyco/blood/releases/download/v0.0.26/blood-0.0.26-$1.tar.gz"
printf '%s  blood.tar.gz\n' "$digest" | shasum -a 256 -c -
mkdir toolchain
tar xzf blood.tar.gz -C toolchain
echo "$PWD/toolchain" >> "${GITHUB_PATH:?}"
./toolchain/blood -V
