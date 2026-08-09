# General Simulator (将军模拟器)

> A Chinese-language strategy and decision-simulation prototype built with Godot 4.4.

## About

The player manages a set of competing state variables—including finance, sovereignty, public pressure, and time—while responding to political, diplomatic, and economic events. Decisions change the global state and lead to different success or failure scenes.

The playable Godot project is stored in the [`将军模拟器`](将军模拟器) directory.

## Highlights

- Event-driven decision scenes covering diplomacy and the economy.
- Global state management for finance, sovereignty, pressure, and elapsed days.
- Multiple win and loss outcomes.
- Pixel-art assets and an integrated Aseprite importer.
- Scene and background-music managers implemented as Godot autoloads.
- Desktop export presets and a 1920×1080 canvas.

## Requirements

- [Godot 4.4](https://godotengine.org/) or a compatible newer 4.x release
- Aseprite is optional unless you need to reimport the `.aseprite` source assets

## Run the project

```bash
git clone https://github.com/KaiserIIII/jiangjun.git
cd jiangjun/将军模拟器
godot --editor project.godot
```

Alternatively, import `将军模拟器/project.godot` from the Godot Project Manager and press **F6/F5** to run it.

## Aseprite configuration

The project includes the `nklbdev.aseprite_importers` add-on. The committed `project.godot` contains a developer-specific Aseprite executable path. If you need to reimport source artwork, update the path under:

```text
Project Settings → Advanced Settings → Aseprite Importers
```

## Project layout

```text
将军模拟器/
├── project.godot
├── Global.gd                 # Shared game state and end-condition checks
├── daima/                    # Scene, UI, and music scripts
├── bisic/                    # Core scenes
├── event/                    # Diplomacy, economy, and ending events
├── source/                   # Art, fonts, and audio assets
└── addons/                   # Godot Aseprite importer
```

## Asset and licensing notice

The included Aseprite importer carries its own MIT license under `将军模拟器/LICENSE`. That file does not necessarily license the game code, artwork, fonts, or audio as a whole. Some media may be third-party material; verify the rights for every asset before publishing or redistributing a build.
