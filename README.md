# homebrew-axross

Homebrew tap for the axross apps.

```sh
brew tap c0decave/axross
brew install axross-amp          # music player (macOS and Linux)
brew install axross-markdown     # Markdown viewer
brew install axross              # file manager
brew install axross-displayforge # monitor configuration, command line (Linux only)
```

| Formula | What | Platforms | Built from |
|---|---|---|---|
| `axross-amp` | Music player: gapless playback, equalizer, visualizations, internet radio | macOS, Linux | Rust source (`cargo install`) |
| `axross-displayforge` | xrandr/arandr replacement for X11 and Wayland, CLI only | Linux | Rust source |
| `axross-markdown` | Markdown viewer (`axross-markdown`, `axross-mdcat`) | macOS, Linux | Python sdist in a private virtualenv |
| `axross` | Multi-protocol file manager | macOS, Linux | Python sdist in a private virtualenv |

Notes

- The Python formulae take Qt (`pyqt`), Pillow and cryptography from their own Homebrew
  formulae. Homebrew's `pyqt` is PyQt6 6.12, newer than the `PyQt6<6.12` cap in the apps'
  metadata; the cap is not enforced by the formulae (see `caveats`).
- Updates come from `brew upgrade`. The apps can look for releases on GitHub by themselves;
  for `axross-amp` set `AXROSS_AMP_NO_UPDATE_CHECK=1` to stop that.
- Bottles are not published yet; everything builds from source (Rust is needed for the
  build and is installed by Homebrew automatically).

Licence of this tap: Apache-2.0 (see `LICENSE`), like the apps. The apps have their own licences.
