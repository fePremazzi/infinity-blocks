# Infinity Blocks

A falling-block puzzle that drifts from calm to intense across the cosmos. Made with Godot 4.4.1 in GDScript and pixel art, for Windows.

![Infinity Blocks gameplay](docs/itch/gameplay.gif)

- **Marathon**, **Sprint**, **Ultra** and **Infinite** modes.
- Modern rules: hold, 5-piece preview, SRS wall kicks, T-spins, back-to-back, combos and perfect clears, on a deterministic simulation with replays.
- Six regions of space in parallax, music by region and lots of juice.
- Keyboard and controller with remapping, accessibility options, English and Brazilian Portuguese.

Download: coming soon on itch.io. Builds of each version are attached to the [GitHub Releases](https://github.com/fePremazzi/infinity-blocks/releases).

## Run from source

1. Install [Godot 4.4.1](https://github.com/godotengine/godot/releases/tag/4.4.1-stable) (standard, not .NET).
2. Open the project folder in Godot, or run `godot --path .`.

Tests ([gdUnit4](https://github.com/MikeSchulze/gdUnit4)): `GODOT_BIN=<path to Godot console> bash tools/run_tests.sh`.

## Build for Windows

```bash
GODOT_BIN=<path to Godot console> bash tools/build_windows.sh 0.1.0
```

It installs the export templates and rcedit (checked by hash), exports, sets the icon and version info, runs a headless smoke test of the build and writes `build/InfinityBlocks-v0.1.0-windows.zip`. A `vX.Y.Z` tag does the same in GitHub Actions (`.github/workflows/release.yml`) and publishes it.

## Project docs

- [Game design document](docs/gdd.md) (Portuguese)
- [Manual tests](docs/manual-tests.md)
- [Changelog](CHANGELOG.md)

## License

- **Code:** [MIT](LICENSE).
- **Original art, logo, the Micro pixel font and original sounds:** all rights reserved — see [ASSETS-LICENSE.md](ASSETS-LICENSE.md).
- **Third-party assets** (music, sound effects, the monogram font): each under its own license, listed in [CREDITS.md](CREDITS.md).
