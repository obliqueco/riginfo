![riginfo](brand/banner.png)

**See your system at a glance.** Run `riginfo` to see your OS, hardware, memory, disk usage and battery alongside your distro logo. Written in [Blood](https://github.com/anomalyco/blood) for Linux and macOS.

## Install

```sh
curl -fsSL https://github.com/obliqueco/riginfo/releases/latest/download/install.sh | sh
```

The installer verifies the download and puts `riginfo` in `~/.local/bin`. If that directory isn’t on your PATH, run `~/.local/bin/riginfo` directly.

Supports Apple Silicon Macs and glibc Linux on x86-64 and ARM64. [Install with Homebrew](GUIDE.md#homebrew) · [Read the installer](install.sh) · [Download a binary](https://github.com/obliqueco/riginfo/releases/latest)

## Preview

![riginfo in the Nord preset on macOS, with a rainbow Apple logo and usage bars for memory, swap, disk and battery](brand/preview.png)

```sh
riginfo --preset nord --no-icons --logo-type blocks --modules os,host,kernel,uptime,cpu,gpu,memory,swap,disk,battery
```

## Try it

```sh
riginfo
riginfo --preset nord --logo riginfo
riginfo --preset classic --logo arch
riginfo --modules cpu,memory,disk --json
```

Run `riginfo --gen-config` to customize the modules, logo and colors in `~/.config/riginfo/config.jsonc`. Existing configs are never overwritten.

[Full guide](GUIDE.md) · [Example configs](examples) · [Brand assets](brand) · [Build from source](GUIDE.md#build-and-run)
