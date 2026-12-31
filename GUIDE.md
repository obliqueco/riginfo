# riginfo guide

A Linux and macOS system summary written in Blood, inspired by [Fastfetch](https://github.com/fastfetch-cli/fastfetch). It selects a distro logo on Linux and a rainbow Apple on macOS. Both platforms support custom PNGs, text art and JSON. The default modules run without subprocesses.

## Install

The repository is private. Install the GitHub CLI and sign in with an account that has read access. No compiler is required for a release install. Choose one method.

### Homebrew

```sh
gh auth login
gh auth setup-git
brew tap obliqueco/riginfo https://github.com/obliqueco/riginfo.git
brew trust --formula obliqueco/riginfo/riginfo  # Homebrew 7+
brew install obliqueco/riginfo/riginfo
riginfo --preset blood
```

On Homebrew versions without the trust command, skip that line. The tap uses the authenticated GitHub CLI for private release archives. If you already use SSH for GitHub, skip `gh auth setup-git` and use `git@github.com:obliqueco/riginfo.git` as the tap URL. Upgrade with `brew update` and `brew upgrade obliqueco/riginfo/riginfo`. Remove with `brew uninstall riginfo`.

### Standalone binary

```sh
gh release download --repo obliqueco/riginfo --pattern install.sh
sh install.sh
~/.local/bin/riginfo --version
```

The installer downloads the matching archive and SHA-256 file, verifies the archive and version, then replaces the executable in `~/.local/bin`. Set `RIGINFO_BIN_DIR` to change the location or `RIGINFO_VERSION=v0.1.0` to pin a release. Put the install directory on your PATH. Re-run the installer to update, or remove the installed file to uninstall.

Releases cover Apple Silicon macOS and glibc Linux on ARM64 and x86-64. Archives include the executable, examples and documentation. macOS binaries are not notarized.

## Build and run

Use Blood 0.0.26 on macOS or Linux. The commands below build for the current platform. Linux executables were tested with glibc on ARM64 and x86-64.

```sh
blood pkg fetch
blood build --release -o riginfo
./riginfo
./riginfo --no-logo --modules cpu,gpu,memory,disk,battery
./riginfo --json --modules model,kernel,uptime
./riginfo --help
```

For development, use `blood run -- --no-color`. Run `blood check`, `blood test` and `blood lint` after changes.

## Linux

```sh
./riginfo --preset classic
./riginfo --config examples/linux.jsonc
./riginfo --modules os,de,wm,session,packages --json
```

- **Distribution and logo.** Riginfo reads `/etc/os-release` or `/usr/lib/os-release` without executing shell code. It checks `ID` first, then `ID_LIKE`, and falls back to the Linux penguin. Use `--logo` to override the choice.
- **Desktop.** `de` reads the current desktop, `session` reports Wayland, X11 or a text session, and `wm` infers the compositor from session variables and common desktop defaults. An explicit session type wins. When both sockets are present without a session type, Wayland takes priority. A custom window manager can differ from the desktop default.
- **Packages.** Select `packages` to count installed dpkg records, pacman directories and APK records. If present, `/usr/bin/rpm` is queried directly with a two-second timeout. The APK parser has fixture coverage only. The tested glibc binaries require a compatible loader.
- **Hardware.** CPU, uptime, memory and swap use procfs. Used memory excludes MemAvailable. Disk usage is allocated blocks on `/`. Containers may report host CPU, RAM and uptime. Host names come from DMI or the device tree. GPU reports DRM PCI IDs and drivers. Display lists connected DRM outputs and the first advertised mode, which can differ from the active mode. Battery reads the first system battery in sysfs.
- **Privacy.** `localip` is opt-in. It returns the first non-loopback local IPv4 host route from the kernel routing table, which may be a secondary interface. No external lookup is made.

The CLI was exercised in Ubuntu, Debian and Fedora ARM64 containers and an Arch x86-64 container. Desktop environment variables and simulated sysfs files cover GUI and laptop cases in the [Linux tests](src/linux/linux_tests.blood). Live graphical sessions and physical Linux devices have not been verified.

## Presets and themes

```sh
./riginfo --preset blood
./riginfo --preset classic --logo linux
./riginfo --preset nord --logo arch --logo-type braille
./riginfo --preset catppuccin --no-icons
./riginfo --theme auto --bars --border
```

Choose `minimal` for six lines, `classic` for a detailed summary with ASCII art, or `blood`, `catppuccin`, `nord` and `tokyo-night` for framed sections and gradient meters. Presets apply after the config file. Individual CLI options take precedence. Use `--no-icons` if your font lacks Nerd Font glyphs. Toggle meters and frames with `--bars`, `--no-bars`, `--border` and `--no-border`.

For just the palette, use `--theme` with `classic`, `blood`, `catppuccin`, `nord`, `tokyo-night`, `dark`, `light` or `auto`. Auto selects light for a white background reported via COLORFGBG (7 or 15), and dark otherwise. Try [the example layout](examples/nord.jsonc) with `./riginfo --config examples/nord.jsonc`.

## Logos

```sh
./riginfo --list-logos
./riginfo --logo macos --logo-quality high --logo-width 38
./riginfo --logo blood --logo-type classic
./riginfo --logo mint --logo-type shaded
./riginfo --logo blood --logo-width 20 --logo-position right
./riginfo --logo arch --logo-type ascii
./riginfo --logo ubuntu --logo-type blocks
./riginfo --logo ~/Pictures/avatar.png --logo-position top --logo-padding 1
```

Choose `auto` (host OS), `macos`, `apple`, `arch`, `ubuntu`, `fedora`, `debian`, `nixos`, `windows`, `riginfo`, `blood`, `linux`, `mint`, `alpine`, `gentoo`, `manjaro`, `opensuse`, `freebsd`, `popos`, `none` or a PNG path. An explicit logo overrides OS detection. See [logo sources](LOGOS.md).

- **Quality** defaults to `auto`, which uses 768 × 768 PNGs for inline graphics and 192 × 192 for text. Force either size with `--logo-quality high` or `--logo-quality standard`. Custom files retain their original resolution.
- **Art styles** include `classic` for hand-drawn ASCII (Apple, Arch, Linux, Windows and Blood), `shaded` for a ten-character density ramp and `braille` for eight dots per cell. Classic falls back to scalable ASCII for other marks or when the drawing exceeds the requested width.
- **Image output** uses the [Kitty graphics protocol](https://sw.kovidgoyal.net/kitty/graphics-protocol/) for Ghostty, Kitty and WezTerm, and [inline images](https://iterm2.com/documentation-images.html) for iTerm2. Detection uses TERM and TERM_PROGRAM. The modes `auto`, `image` and `custom` prefer inline images and fall back to Unicode blocks. The source determines which PNG to use.
- **Text output** uses `blocks` for half-block pixels or `ascii` for printable ASCII art. These work in terminals without inline graphics. Piping, disabling color, screen/tmux and short windows suppress image commands. Narrow windows stack the logo above the fields.
- **Sizing** uses 4–120 columns and a gap of 0–32 columns (rows for top placement). Height assumes two square pixels per character cell, capped at 60 rows. PNGs are limited to 8 MiB and 16,777,216 pixels.

## Configuration

```sh
./riginfo --gen-config
./riginfo --config ./examples/compact.jsonc
./riginfo --no-config
```

Existing `bloodfetch/config.jsonc` files are read if no riginfo config exists. The default path is `$XDG_CONFIG_HOME/riginfo/config.jsonc` or `~/.config/riginfo/config.jsonc`. Generation creates missing directories and refuses to overwrite a file. Combine `--gen-config` with `--config PATH` to choose a destination. Command-line options override the loaded file. Paths beginning with `~/` expand to the home directory. Relative paths use the current working directory.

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

The logo section accepts `quality` and all the CLI logo types. The display section accepts `theme`, `icons`, `bars`, `border` and `barWidth` (2–40). Use `system`, `hardware` and `usage` in the module list to insert section headings.

`accent` is a 256-color palette index (0–255) used when no RGB theme is set. `keyWidth` is the minimum label width (0–64). The display separator follows each padded key. Module lists accept repeatable `separator` (horizontal rule), `break` (blank row) and `colors` (terminal swatches) alongside at least one unique data field. JSON skips all decorations and logo loading.

## Output

The default order is `title,os,model,kernel,uptime,cpu,gpu,memory,disk,battery,shell,terminal`. Pass a comma-separated list without spaces to select and reorder fields. Unknown or duplicate fields and invalid arguments exit with status 2. Only selected modules run.

Additional modules are opt-in. The following readings describe macOS. For example, run `./riginfo --modules host,display,wm,packages,shell,font,swap,locale`.

| Key | Reading |
| --- | --- |
| host | Marketing name from the Apple device tree, when available |
| display | Each active CoreGraphics mode in backing pixels with reported refresh rate. Scaled modes can differ from physical panel resolution. |
| wm | Standard macOS compositor name |
| de, session | Aqua and Quartz on macOS |
| packages | Installed Homebrew formula and cask directories under the selected prefix |
| swap | Used and allocated swap from vm.swapusage |
| localip | Primary local IPv4 from SystemConfiguration. Omitted from presets to keep screenshots private. |
| font | TERMINAL_FONT override or Ghostty font-family and font-size from standard config paths with [Ghostty defaults](https://ghostty.org/docs/config). Does not resolve includes, launch overrides or live zoom. |
| locale | LC_ALL, LC_MESSAGES or LANG, in priority order |

- The title uses the login environment and short hostname. Omit it when sharing output publicly.
- Model is the hardware identifier. CPU count is logical processors. Uptime comes from the boot timestamp.
- GPU shows the first IOAccelerator model and core count when available.
- Memory shows used and installed GiB. Like [Fastfetch on macOS](https://github.com/fastfetch-cli/fastfetch/blob/dev/src/detection/memory/memory_apple.c), it subtracts free pages excluding speculative pages, plus file-backed cache, from total RAM.
- Disk shows total capacity minus space available to the user on the startup filesystem. On APFS this includes space consumed by other volumes in the shared container. Values can differ from Finder, which can count purgeable storage as available.
- Battery shows the internal battery percentage and power state. Machines without an AppleSmartBattery service report unavailable.
- Shell comes from SHELL. System zsh uses the installed module directory for its version. Other shells use exported version variables when available. Terminal uses TERM_PROGRAM with TERM as a fallback, so it can show a terminal type such as dumb in a noninteractive session.
- Use `--no-color` or set a nonempty NO_COLOR to suppress ANSI colors. Redirected output and TERM=dumb disable colors automatically. Use `--no-logo` to hide the Unicode art.
- JSON is a single object of display strings without styling. Unavailable readings use "unknown".

## Source layout

- [CLI and module order](src/main.blood), [JSONC configuration](src/config.blood) and [logo renderer](src/logo.blood)
- [Platform dispatch](src/platform.blood), [Linux](src/linux/detect.blood), [macOS](src/macos.blood), [memory](src/memory.blood) and [disk](src/disk.blood)
- [IOKit registry access](src/registry.blood), [GPU](src/gpu.blood) and [battery](src/battery.blood)
- [Value formatting](src/format.blood) and [terminal rendering](src/render.blood)
- [Desktop](src/desktop.blood), [session](src/session.blood), [themes](src/themes.blood) and [text art](src/text_art.blood)
- [Core tests](src/fetch_tests.blood) and [feature tests](src/feature_tests.blood)

To add a field, register its name in `available_keys()` or `defaults()` and add a matching case to `detect()`. Both output modes share the readings.
