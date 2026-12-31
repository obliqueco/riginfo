# bloodfetch

A macOS system summary written in Blood, inspired by [Fastfetch](https://github.com/fastfetch-cli/fastfetch). It prints a red droplet beside your system information. The standalone executable calls Darwin directly and launches no subprocesses.

## Build and run

Tested with Blood 0.0.26 on Apple Silicon.

```sh
blood build --release -o bloodfetch
./bloodfetch
./bloodfetch --no-logo --modules cpu,gpu,memory,disk,battery
./bloodfetch --json --modules model,kernel,uptime
./bloodfetch --help
```

For development, use `blood run -- --no-color`. Run `blood check`, `blood test` and `blood lint` after changes.

## Output

The default order is `title,os,model,kernel,uptime,cpu,gpu,memory,disk,battery,shell,terminal`. Pass a comma-separated list without spaces to select and reorder fields. Unknown or duplicate fields and invalid arguments exit with status 2. Only selected modules run.

- The title uses the login environment and short hostname. Omit it when sharing output publicly.
- Model is the hardware identifier. CPU count is logical processors. Uptime comes from the boot timestamp.
- GPU shows the first IOAccelerator model and core count when available.
- Memory shows used and installed GiB. Like [Fastfetch on macOS](https://github.com/fastfetch-cli/fastfetch/blob/dev/src/detection/memory/memory_apple.c), it subtracts free pages excluding speculative pages, plus file-backed cache, from total RAM.
- Disk shows total capacity minus space available to the user on the startup filesystem. On APFS this includes space consumed by other volumes in the shared container. Values can differ from Finder, which can count purgeable storage as available.
- Battery shows the internal battery percentage and power state. Machines without an AppleSmartBattery service report unavailable.
- Shell comes from SHELL. Terminal uses TERM_PROGRAM with TERM as a fallback, so it can show a terminal type such as dumb in a noninteractive session.
- Use `--no-color` or set a nonempty NO_COLOR to suppress ANSI colors. Redirected output and TERM=dumb disable colors automatically. Use `--no-logo` to hide the Unicode art.
- JSON is a single object of display strings without styling. Unavailable readings use "unknown".

## Source layout

- [CLI and module order](src/main.blood)
- [System detection and dispatch](src/macos.blood), [memory](src/memory.blood) and [disk](src/disk.blood)
- [IOKit registry access](src/registry.blood), [GPU](src/gpu.blood) and [battery](src/battery.blood)
- [Value formatting](src/format.blood) and [terminal rendering](src/render.blood)
- [Tests](src/fetch_tests.blood)

To add a field, register its name in `defaults()` and add a matching case to `detect()`. Both output modes share the readings. Keep labels within nine ASCII characters for the current column width.
