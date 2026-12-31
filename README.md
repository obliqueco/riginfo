![riginfo](brand/banner.png)

**See your system at a glance.** Run `riginfo` to show your OS, hardware, memory, disk usage and battery alongside your distro logo. Written in [Blood](https://github.com/anomalyco/blood) for Linux and macOS.

## Install

Sign in with [GitHub CLI](https://cli.github.com/) using `gh auth login`. You’ll need read access to this private repository.

```sh
gh release download -R obliqueco/riginfo -p install.sh -O - | sh
```

The installer checks the download and puts `riginfo` in `~/.local/bin`. If that directory isn’t on your PATH, run `~/.local/bin/riginfo` directly.

Supports Apple Silicon Macs and glibc Linux on x86-64 and ARM64. [Homebrew instructions](GUIDE.md#homebrew) · [Download a release](https://github.com/obliqueco/riginfo/releases/latest)

## Try it

```sh
riginfo
riginfo --preset nord --logo riginfo
riginfo --preset classic --logo arch
riginfo --modules cpu,memory,disk --json
```

## Make it yours

Run `riginfo --gen-config` to create `~/.config/riginfo/config.jsonc`. Edit the module list, logo and colors, then run `riginfo` again. Existing configs are never overwritten.

[Full guide](GUIDE.md) · [Example configs](examples) · [Brand assets](brand) · [Build from source](GUIDE.md#build-and-run)
