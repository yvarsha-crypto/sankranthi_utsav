# Architecture

`main.tscn` holds one Node3D that runs `main.gd`. Everything else is created at runtime.

## States
tour -> menu (outfit, cart, level) -> race <-> pause -> end -> race or menu

## Parts of main.gd
| Area | Functions |
|---|---|
| Menus | screen, tour, pick_outfit, pick_cart, pick_level |
| World | build, part, box, cyl, ball, person, team |
| Road curve | curve, heading |
| Race | start, _process, _unhandled_input, place, finish |
| Route map | draw_map |
| Audio | player_for, tone, wav, play |

## Design notes
- The player's position is stored as a lane offset; `curve(z)` bends it into the world.
- Road length, obstacles, rivals and curve sharpness grow with the level number.
- Progress is saved in `user://save.cfg`.
