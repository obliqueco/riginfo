#!/bin/sh
# Run in a tag checkout after downloading all three CI artifacts.
set -eu
tag=${GITHUB_REF_NAME:?}
version=$(awk -F'"' '/^    version:/ {print $2}' package.blood)
[ "$tag" = "v$version" ] || exit 1
[ "$GITHUB_REF_TYPE" = tag ] || exit 1
cd dist
for target in macos-arm64 linux-arm64 linux-x86_64; do
  tar tzf "riginfo-$target.tar.gz" | grep -Fx riginfo
done
sha256sum riginfo-macos-arm64.tar.gz riginfo-linux-arm64.tar.gz riginfo-linux-x86_64.tar.gz > SHA256SUMS
mkdir -p ../Formula
sed -e "s/@VERSION@/$version/g" \
    -e "s/@MAC_ARM@/$(awk 'NR==1 {print $1}' SHA256SUMS)/" \
    -e "s/@LINUX_ARM@/$(awk 'NR==2 {print $1}' SHA256SUMS)/" \
    -e "s/@LINUX_X64@/$(awk 'NR==3 {print $1}' SHA256SUMS)/" \
    ../scripts/formula.rb.in > ../Formula/riginfo.rb
ruby -c ../Formula/riginfo.rb
gh release create "$tag" --verify-tag --title "riginfo $version" --generate-notes \
  riginfo-*.tar.gz SHA256SUMS ../install.sh
cd ..
git config user.name 'github-actions[bot]'
git config user.email '41898282+github-actions[bot]@users.noreply.github.com'
git add Formula/riginfo.rb
git commit -m "Update Homebrew formula for $tag"
git push origin HEAD:main
