# Logo sources

[Standard](src/logos.blood) and [high-resolution](src/hd.blood) artwork consists of transparent 192 × 192 and 768 × 768 PNGs encoded as standard base64. No separate assets directory is needed at runtime.

The 15 third-party silhouettes come from [Simple Icons 11.15.0](https://github.com/simple-icons/simple-icons/tree/11.15.0/icons), distributed under [CC0](https://github.com/simple-icons/simple-icons/blob/11.15.0/LICENSE.md). The brand names and marks belong to their respective owners. See the [Simple Icons disclaimer](https://github.com/simple-icons/simple-icons/blob/11.15.0/DISCLAIMER.md). These are unofficial renderings. The Blood droplet is original artwork for this project.

The original source icons are apple, archlinux, ubuntu, fedora, debian, nixos and windows. They were rasterized with resvg 2.6.2. Apple uses a six-band rainbow fill. The other brand marks use #1793D1, #E95420, #51A2DA, #EF2261, #7EBAE4 and #00A4EF respectively.

Additional source icons are linux (#ffca32), linuxmint (#87cf55), alpinelinux (#29a2d1), gentoo (#af9aea), manjaro (#35bf83), opensuse (#73ba25), freebsd (#e94b3c) and popos (#48b9c7). Both resolutions were rendered directly from vector paths.

To add a built-in, encode both sizes with `base64 -i logo.png`, add cases in `embedded()` and `high_res()`, and update `names()` and the built-in tests. To use a personal PNG, just pass `--logo ~/Pictures/logo.png`.

The riginfo mark is original artwork. Its vector masters and typography credits are in [brand](brand/README.md).
