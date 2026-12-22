# ZONER

A modern neon-vector reimagining of the 1981 arcade classic **Qix**, playable both as a single self-contained HTML5 file and as a native macOS application.

### Direct Downloads
- **macOS App (`ZONER.app`)**: [Download `ZONER-macOS.zip`](https://github.com/avdezign/zoner/releases/latest/download/ZONER-macOS.zip)
- **Standalone HTML5 Game**: [Download `ZONER.html`](https://github.com/avdezign/zoner/releases/latest/download/ZONER.html)
- **Release Notes & All Assets**: [Latest Release (`v1.0.0`)](https://github.com/avdezign/zoner/releases/latest)

## Features

- **Starter-to-Overdrive Difficulty Modes**:
  - **Starter (Default)** — 70% clear target (Zones 1–2, then 75%), 5 lives, relaxed Qix & Sparx speeds, gentle Fuse that resets on movement, and Push-to-Draw assist.
  - **Standard (`1.25×` pts)** — 75% target, 4 lives, balanced modern arcade pace.
  - **Arcade 1981 (`1.5×` pts)** — 75% target, 3 lives, classic Qix speed, Super Sparx, and hold-to-draw border lock.
  - **Overdrive (`2.0×` pts)** — 80% target, Twin Qix starting Zone 2, high-voltage Sparx, and instant Fuse burn.
- **Modern Neon Graphics**: Multi-layered glowing Qix vector ribbons with additive bloom, rotating electric Sparx, crackling Fuse sparks, circuit-patterned claimed territory (Cyan `1×` Fast / Gold `2×` Slow), particle bursts, screen shake, and rotating per-level color palettes.
- **Procedural Synthwave Audio**: 100% Web Audio API sound engine with adaptive background synth bass/arp, pitch-reactive draw laser hum, polyphonic capture chords, Fuse crackle, shatter SFX, and independent Music (`M`) and SFX (`N`) toggles.
- **Classic Qix Depth**: Fast vs. 2× Slow draws, over-claim percentage bonuses, and **Quantum Split** multipliers when slicing between Twin Qix.

## How to Play

### Option 1: Standalone HTML5 (Any OS / Browser)
Download [ZONER.html](https://github.com/avdezign/zoner/releases/latest/download/ZONER.html) and double-click it — it has zero external dependencies and runs completely offline in Safari, Chrome, Firefox, or Edge.

### Option 2: Native macOS Application
Download [ZONER-macOS.zip](https://github.com/avdezign/zoner/releases/latest/download/ZONER-macOS.zip) from the [Latest Release](https://github.com/avdezign/zoner/releases/latest), unzip, and double-click `ZONER.app`.

*(If macOS prompts on first launch because the app is ad-hoc signed, right-click `ZONER.app` → **Open**.)*

### Controls
| Action | Keys |
|---|---|
| Move | `Arrow Keys` or `WASD` |
| Fast Draw (`1×` Cyan) | Push into arena (Starter/Standard) or hold `Space` / `Z` |
| Slow Draw (`2×` Gold Bonus) | Hold `Shift` / `X` |
| Pause / Resume | `P` or `Esc` |
| Toggle Music / SFX | `M` / `N` |
| Quit to Title Menu | `⌂ Quit` button in HUD |

## Building the macOS App from Source

Requires macOS with Xcode Command Line Tools (`swiftc`, `sips`, `codesign`).

```bash
chmod +x macos/build.sh
./macos/build.sh
```

This generates the multi-resolution neon `AppIcon.icns`, compiles [macos/ZonerApp.swift](macos/ZonerApp.swift), embeds [ZONER.html](ZONER.html), and ad-hoc signs `ZONER.app`.
