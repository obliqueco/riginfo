# Releasing riginfo

1. Update the version in `package.blood` and the `--version` output in `src/main.blood`. Run `scripts/build.sh macos-arm64` on Apple Silicon or use the matching Linux target name. CI checks that the versions agree.
2. Push the commit to main. Confirm the Build workflow passed on macOS ARM64, Linux ARM64 and Linux x86-64. Use the latest main commit, since the release job pushes the generated formula as a fast-forward.
3. Create and push a tag matching the manifest, for example `git tag v0.2.0 && git push origin v0.2.0`. Avoid pushing changes to main until publication finishes.
4. The tag workflow builds and tests again, publishes the three archives, SHA256SUMS and install.sh, then updates the tap formula. Pull main with `git pull --ff-only`. Test the downloaded installer in a temporary RIGINFO_BIN_DIR and run `brew test theoslater/riginfo/riginfo`.

If publication succeeds but the formula push fails, use the release checksums to update the formula on main. Keep the published tag and binaries unchanged. Never overwrite a released version.
