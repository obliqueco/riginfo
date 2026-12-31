# Logo sources

[Embedded artwork](src/logos.blood) consists of transparent 192 × 192 PNGs encoded as standard base64. No separate assets directory is needed at runtime.

The Apple, Arch Linux, Ubuntu, Fedora, Debian, NixOS and Windows silhouettes come from [Simple Icons 11.15.0](https://github.com/simple-icons/simple-icons/tree/11.15.0/icons), distributed under [CC0](https://github.com/simple-icons/simple-icons/blob/11.15.0/LICENSE.md). The brand names and marks belong to their respective owners. See the [Simple Icons disclaimer](https://github.com/simple-icons/simple-icons/blob/11.15.0/DISCLAIMER.md). These are unofficial renderings. The Blood droplet is original artwork for this project.

The source icons are apple, archlinux, ubuntu, fedora, debian, nixos and windows. They were rasterized with resvg 2.6.2. Apple uses a six-band rainbow fill. The other brand marks use #1793D1, #E95420, #51A2DA, #EF2261, #7EBAE4 and #00A4EF respectively.

To add a built-in, encode a square transparent PNG with `base64 -i logo.png`, add a case in `embedded()`, and update the help and built-in tests. To use a personal PNG, just pass `--logo ~/Pictures/logo.png`.
