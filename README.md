# Sankranthi Utsav: Eddula Ata

A 3D bullock cart racing game celebrating the Sankranthi festival, built with Godot.

**Play online:** https://yvarsha-crypto.github.io/sankranthi_utsav/

## Overview and objectives
Theme: *Festival-Based Game Development*. The player races a decorated bullock cart through a festive village.

- Present Sankranthi village traditions in a playable form.
- Offer simple controls with rising difficulty over 50 levels.
- Run in a web browser with free tools only.

## Festival theme and concept
Sankranthi is a harvest festival, widely celebrated in Andhra Pradesh and Telangana. Eddula Ata (bull games) inspires the race. The scenery shows thatched houses, palm trees, kites, bunting, marigold arches and cheering villagers.

## Features
- How-to-play tour, 4 outfits and 3 carts
- 50 levels on a winding level map, with 1 to 3 stars each
- Curved roads, rival carts, coins and obstacles (rocks, pots, haystacks)
- Route map, countdown, time limit, pause and saved progress
- Festival song during races, with coin and crash sounds

## Gameplay
| Key | Action |
|---|---|
| Mouse | Choose menu options |
| Up (tap repeatedly) | Urge the bulls |
| Left / Right | Steer |
| P | Pause |
| M | Mute the song |

- Finish in the top 3 before time runs out to unlock the next level.
- A third obstacle hit ends the race.
- Points: coins x 10, minus 50 per hit. A win adds 500, 300 or 200 for 1st, 2nd or 3rd, plus 100 for each level after the first. A race never scores below 0.
- Stars: 3 for 1st, 2 for 2nd, 1 for 3rd.

| Cart | Top speed | Speed per tap | Steering |
|---|---|---|---|
| Marigold | 26 | 3.0 | 9 |
| Peacock | 29 | 2.6 | 8 |
| Parrot | 25 | 3.2 | 12 |

## Technology stack
- Godot Engine 4 (GDScript, Compatibility renderer)
- 3D models built in code from basic shapes
- Git, GitHub and GitHub Pages

## Architecture and structure
See [documentation/ARCHITECTURE.md](documentation/ARCHITECTURE.md).

```
project.godot      Project settings
main.tscn          Entry scene
main.gd            Game logic, scenery and interface
music.mp3          Festival song
index.*            Web build served by GitHub Pages
documentation/     Architecture, changelog, screenshots
```

## Setup and run
1. Install [Godot 4.3 or later](https://godotengine.org/download).
2. `git clone https://github.com/yvarsha-crypto/sankranthi_utsav.git`
3. In Godot, choose **Import**, select `project.godot`, then press **F5**.

**Web build:** install the Web export templates, open **Project > Export > Web** (Thread Support off), and export to `index.html` in the project folder. In GitHub **Settings > Pages**, choose **main** and **/ (root)**.

## Screenshots
| How to play | Level map |
|---|---|
| ![Tour](documentation/screenshots/tour.png) | ![Level map](documentation/screenshots/levels.png) |

| Outfit selection | Race |
|---|---|
| ![Outfits](documentation/screenshots/outfits.png) | ![Race](documentation/screenshots/race.png) |

## Known limitations
Keyboard is needed to race, so phones are not supported. Graphics are low-poly.

## Credits and references
- Developer: Varsha
- Code written with the help of Claude (Anthropic)
- [Godot Engine](https://godotengine.org), MIT licence
- Music: `music.mp3` (Sankranthi Utsav). **Source and licence: TO BE ADDED**

## Licence
The code is under the [MIT License](LICENSE). The music is not covered by it.
