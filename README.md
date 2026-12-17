# Stranded in the Arcane
**The First Echo** is a short first-person exploration prototype for Godot 4.8 on PC. You wake in the open cell of a wrecked prison ship. Listen to the forest and watch what moves when it sings.

## Play
Download and extract the [source ZIP](https://github.com/brharrii/Test_Game/archive/refs/heads/main.zip) or clone this repository. Import project.godot in Godot 4.8 and press F5. Press Enter at the title. The scene is built at runtime, so the editor viewport starts empty.

| Input | Action |
| --- | --- |
| Mouse / WASD | Look / move |
| Shift / Space | Sprint / jump |
| E | Inspect or take a nearby object |
| Left mouse | Sound a held crystal |
| J | Read field notes |
| Esc | Pause or resume |
| Enter | Begin, return after death or replay after the ending |
| Q in pause menu | End this life and quit |

The scene ends at the ring across the ravine. Death resets the crossing, inventory and wildlife. The resonance observation survives in user://first_echo.cfg. Quitting ends the run. There is no mid-run save yet.

## Scope
One authored route with simple geometric models, synthesized tones, one magical interaction and one territorial animal. The animal uses direct pursuit within the near bank. It can clip through scenery. Casting twice can be fatal. This is an early test of whether discovery and risk work together. The [design document](GAME_DESIGN.md) covers future systems including the search countdown, levels, weapons, map annotations and multiple regions.

## Smoke tests
Run from the repository root with the Godot executable on your path. Look for PASS lines and no script errors.

```sh
godot --headless --fixed-fps 60 --quit-after 950 --self-test
godot --headless --quit-after 10 --test-journal
```

The first test checks interactions, a lethal fall, a hostile encounter, reset and a simulated walk from the cell to the ring. The second checks writing and reading a temporary journal entry.
