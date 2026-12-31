# bloodfetch

A macOS system summary written in Blood, inspired by [Fastfetch](https://github.com/fastfetch-cli/fastfetch). It displays a rainbow Apple, another built-in logo or a custom PNG alongside your system information. The standalone executable calls Darwin directly and launches no subprocesses.

## Build and run

Tested with Blood 0.0.26 on Apple Silicon.

```sh
blood pkg fetch
blood build --release -o bloodfetch
./bloodfetch
./bloodfetch --no-logo --modules cpu,gpu,memory,disk,battery
./bloodfetch --json --modules model,kernel,uptime
./bloodfetch --help
```

For development, use `blood run -- --no-color`. Run `blood check`, `blood test` and `blood lint` after changes.

## Logos

```sh
./bloodfetch --logo macos
./bloodfetch --logo blood --logo-width 20 --logo-position right
./bloodfetch --logo arch --logo-type ascii
./bloodfetch --logo ubuntu --logo-type blocks
./bloodfetch --logo ~/Pictures/avatar.png --logo-position top --logo-padding 1
```

Choose `auto` (macOS), `macos`, `apple`, `arch`, `ubuntu`, `fedora`, `debian`, `nixos`, `windows`, `blood`, `none` or a PNG path. Artwork selection is independent of OS detection. See [logo sources](LOGOS.md).

- **Image output** uses the [Kitty graphics protocol](https://sw.kovidgoyal.net/kitty/graphics-protocol/) for Ghostty, Kitty and WezTerm, and [inline images](https://iterm2.com/documentation-images.html) for iTerm2. Detection uses TERM and TERM_PROGRAM. The modes `auto`, `image` and `custom` prefer inline images and fall back to Unicode blocks. The source determines which PNG to use.
- **Text output** uses `blocks` for half-block pixels or `ascii` for printable ASCII art. These work in terminals without inline graphics. Piping, disabling color, screen/tmux and short windows suppress image commands. Narrow windows stack the logo above the fields.
- **Sizing** uses 4–120 columns and a gap of 0–32 columns (rows for top placement). Height assumes two square pixels per character cell, capped at 60 rows. PNGs are limited to 8 MiB and 16,777,216 pixels.

## Configuration

```sh
./bloodfetch --gen-config
./bloodfetch --config ./examples/compact.jsonc
./bloodfetch --no-config
```

The default path is `$XDG_CONFIG_HOME/bloodfetch/config.jsonc` or `~/.config/bloodfetch/config.jsonc`. Generation creates missing directories and refuses to overwrite a file. Combine `--gen-config` with `--config PATH` to choose a destination. Command-line options override the loaded file. Paths beginning with `~/` expand to the home directory. Relative paths use the current working directory.

The file accepts JSON with line and block comments (up to 1 MiB). All sections and settings are optional. Use standard JSON commas without trailing commas. For example,

```jsonc
{
  // The built-in names and sizing options match the CLI.
  "logo": {
    "source": "macos", "type": "auto", "position": "left",
    "width": 24, "padding": 3
  },
  "display": {
    "color": true, "accent": 203, "keyWidth": 8, "separator": "  ›  "
  },
  "modules": ["title", "separator", "os", "cpu", "gpu", "break", "memory", "colors"]
}
```

`accent` is a 256-color palette index (0–255). `keyWidth` is the minimum label width (0–64). The display separator follows each padded key. Module lists accept repeatable `separator` (horizontal rule), `break` (blank row) and `colors` (terminal swatches) alongside at least one unique data field. JSON skips all decorations and logo loading.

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

- [CLI and module order](src/main.blood), [JSONC configuration](src/config.blood) and [logo renderer](src/logo.blood)
- [System detection and dispatch](src/macos.blood), [memory](src/memory.blood) and [disk](src/disk.blood)
- [IOKit registry access](src/registry.blood), [GPU](src/gpu.blood) and [battery](src/battery.blood)
- [Value formatting](src/format.blood) and [terminal rendering](src/render.blood)
- [Tests](src/fetch_tests.blood)

To add a field, register its name in `defaults()` and add a matching case to `detect()`. Both output modes share the readings.
