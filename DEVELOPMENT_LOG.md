# Development Log — Sankranthi Utsav: The Village Festival Challenge

A concise record of completed development milestones, architecture, and known limitations. Update this file after each future milestone.

---

## 1. Project Overview
**Sankranthi Utsav – The Village Festival Challenge** is a beginner-friendly 3D festival game prototype set in a traditional South Indian village during Sankranthi. Players explore the decorated village courtyard in third person and approach three marked competition areas: **Rangoli Challenge**, **Rooster Challenge**, and **Bullock Cart Challenge**.

## 2. Technology Used
- **Engine**: Godot **4.8** (`config_version=5`, `GL Compatibility` renderer)
- **Language**: **GDScript** (no C#)
- **Physics**: **Jolt Physics** (enabled in `project.godot`)
- **Assets**: Built-in Godot 3D primitives and `StandardMaterial3D` `.tres` materials (no external plugins or large assets)

## 3. Completed Milestones & Features Implemented

### Milestone 1 — Playable Village Prototype
- Created organized folders: `scenes/`, `scenes/props/`, `scripts/`, `assets/`, `materials/`, and `ui/`.
- Built a 3D village environment featuring:
  - Green village ground (`140m × 140m`) with outer wooden perimeter fence and collisions.
  - Cross-shaped village dirt roads and a central festival courtyard (`14m` radius).
  - 8 traditional tiled-roof village houses (`village_house.tscn`), 8 palm trees (`palm_tree.tscn`), 8 neem trees (`neem_tree.tscn`), and 16 sugarcane patches (`sugarcane_patch.tscn`).
  - Procedural Sankranthi decorations (`village_decorations.gd`): giant central Muggu (Rangoli), overhead marigold/mango-leaf festoons, gently swaying kites, bushes, Bhogi bonfire with flickering `OmniLight3D`, and Pongal hearth pots.
  - Three clearly marked competition areas with arches, themed props, and `Label3D` signs: **Rangoli Challenge** (West), **Rooster Challenge** (East), and **Bullock Cart Challenge** (North).
- Created a third-person player (`player.tscn` / `player_controller.gd`) using built-in 3D shapes with:
  - `WASD` (and Arrow keys) camera-relative movement.
  - `Shift` to run and `Space` to jump (with short coyote time).
  - Smooth mouse-look camera rotation with `SpringArm3D` collision avoidance.
  - `Esc` to release/recapture the mouse cursor.
  - Simple procedural arm and leg swing animation.
- Set `res://scenes/main.tscn` as the main application scene.

### Milestone 2 — Competition Area Interactions
- Reused the three existing `Area3D` `ZoneArea` nodes in `scenes/village.tscn` and added exported `zone_description` text for each competition.
- Added an `interact` Input Map action bound to **`E`** in `project.godot`.
- Updated `scripts/challenge_zone.gd` to emit `zone_entered(zone: Area3D)` and `zone_exited(zone: Area3D)`.
- Updated `scripts/main.gd` to track overlapping zones and enforce a single `_active_zone` so the player cannot accidentally activate multiple competition zones simultaneously.
- Updated `ui/hud.tscn` and `scripts/hud.gd` with:
  - A **`Press E to enter`** interaction prompt when approaching an active competition zone.
  - A centered **Competition Information Panel** showing the competition name, short description, **Play** button, and **Back** button.
  - Pressing **Play** displays a coming-soon status message (no mini-games implemented yet).
  - Pressing **Back** or **`Esc`** closes the panel and restores mouse capture for camera look.
  - Exiting the active zone automatically closes the panel and hides the prompt/banner.
- Kept existing player movement and camera code (`player_controller.gd`, `player.tscn`) unchanged.

## 4. Important Files and Their Purposes
| File | Purpose |
| --- | --- |
| `project.godot` | Engine settings, main scene (`res://scenes/main.tscn`), and Input Map (`move_*`, `jump`, `run`, `interact`). |
| `scenes/main.tscn` | Main entry scene combining `WorldEnvironment`, `SunLight`, `Village`, `Player`, and `HUD`. |
| `scenes/village.tscn` | Complete 3D village layout, roads, houses, trees, sugarcane fields, decorations, and 3 `ChallengeAreas`. |
| `scenes/player.tscn` | Third-person `CharacterBody3D` player model and `SpringArm3D` camera rig. |
| `scenes/props/*.tscn` | Reusable low-poly house, palm tree, neem tree, and sugarcane patch scenes. |
| `ui/hud.tscn` | `CanvasLayer` UI with title card, zone banner, `"Press E to enter"` prompt, info panel, and controls legend. |
| `scripts/main.gd` | Manages active competition zone state, `E` / `Esc` input, and Play/Back actions. |
| `scripts/player_controller.gd` | Third-person movement, running, jumping, mouse camera look, and limb swing animation. |
| `scripts/challenge_zone.gd` | `Area3D` trigger storing zone title, subtitle, and description. |
| `scripts/hud.gd` | Controls visibility and text for HUD banners, prompt, and info panel. |
| `scripts/village_decorations.gd` | Runtime builder for the central Muggu, Rangoli zone pads/bowls, festoons, kites, bushes, and bonfire flicker. |
| `materials/*.tres` | Reusable `StandardMaterial3D` color materials. |

## 5. Current Project Structure
```text
e:\sankranthi-utsav\
├── project.godot
├── DEVELOPMENT_LOG.md
├── icon.svg
├── assets/
│   └── README.md
├── materials/
│   └── (26 .tres StandardMaterial3D files)
├── scenes/
│   ├── main.tscn
│   ├── village.tscn
│   ├── player.tscn
│   └── props/
│       ├── village_house.tscn
│       ├── palm_tree.tscn
│       ├── neem_tree.tscn
│       └── sugarcane_patch.tscn
├── scripts/
│   ├── main.gd
│   ├── player_controller.gd
│   ├── challenge_zone.gd
│   ├── hud.gd
│   └── village_decorations.gd
└── ui/
    └── hud.tscn
```

## 6. Known Bugs or Limitations
- **No playable mini-games yet**: Clicking **Play** inside any competition panel displays a coming-soon message.
- **Primitive art & no audio**: Characters, props, and decorations use built-in Godot shapes and flat colors; there is no sound/music yet.
- **Player remains movable while panel is open**: Player physics continue while the mouse cursor is visible inside the Competition Info Panel. (Pausing movement during modal UI can be added if desired.)
- **No visual testing via automated GUI**: Logic and scene loading were verified headlessly in Godot 4.8; visual polish, camera feel, and UI layout spacing should be checked in the Godot Editor playtest.

## 7. Pending Milestones
- **Milestone 3+**: Build the three mini-games (**Rangoli Challenge**, **Rooster Challenge**, **Bullock Cart Challenge**).
- Add scoring, win/lose feedback, sound effects, background festival music, and optional custom low-poly models/textures in `assets/`.

## 8. Instructions to Run the Game
1. Open **Godot 4.8** and import/open `e:\sankranthi-utsav`.
2. Open `res://scenes/main.tscn` in the FileSystem dock.
3. Click **Play** (▶) or press **`F5`**.
4. **Controls**:
   - `WASD` / Arrow keys: Move
   - `Shift`: Run
   - `Space`: Jump
   - `Mouse`: Rotate camera
   - `E`: Enter active competition area
   - `Esc`: Close info panel (if open) or toggle mouse cursor
