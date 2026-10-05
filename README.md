# General Simulator · 将军模拟器

[简体中文](README_zh.md)

A Chinese-language strategy prototype built with Godot 4.4. Players respond to political, diplomatic, and economic events while managing finance, sovereignty, public pressure, and elapsed time.

## Gameplay and implementation

- Event-driven decisions update shared game state.
- Competing resources and end conditions lead to multiple outcomes.
- Godot autoloads manage state, scene transitions, and background music.
- Pixel-art assets integrate with the Aseprite importer.
- The project uses a 1920×1080 canvas and includes desktop export presets.

## Run

Install Godot 4.4, then import [将军模拟器/project.godot](将军模拟器/project.godot) from the Project Manager and press **F5**.

Alternatively, with Godot available on `PATH`:

```bash
godot --path "将军模拟器" --editor
```

Aseprite is needed only when reimporting the `.aseprite` source assets. Configure its executable path under **Project Settings → Advanced Settings → Aseprite Importers**.

## Project structure

| Path | Responsibility |
| --- | --- |
| [Global.gd](将军模拟器/Global.gd) | Shared state and end-condition checks |
| [daima/](将军模拟器/daima/) | Scene, interface, and music scripts |
| [bisic/](将军模拟器/bisic/) | Core scenes |
| [event/](将军模拟器/event/) | Decisions and ending events |
| [source/](将军模拟器/source/) | Art, fonts, and audio |
| [addons/](将军模拟器/addons/) | Aseprite importer |

## Licensing

The imported add-on includes a license in [将军模拟器/LICENSE](将军模拟器/LICENSE). A project-wide license for the game and its media is not specified; verify asset rights before distributing a build.
