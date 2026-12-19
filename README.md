# BoomShoot-QuakeMaps
A small add-on for [BoomShoot](https://github.com/Rmolimock/BoomShoot) that lets it play existing Quake maps, with the Quake files you already own. It is a translation key and
nothing more: it ties the names and keys found in those maps to BoomShoot's own functions, and gives it Quake-like numbers and the paths of the models
and sounds in your files.

**It ships no Quake content**: no maps, models, sounds, textures or game code. The numbers were measured from the running game; the code was written from
those measurements, the public map editor reference and BoomShoot's documents.

## What you need
- Quake, with `pak0.pak` and `pak1.pak` in its `id1` folder. The shareware `pak0.pak` alone holds the first episode only (not tested).
- Ironwail, the engine BoomShoot is made for.
- To build: the BoomShoot source in a folder next to this one, and the FTEQCC compiler.

## Build
```
BoomShoot/
BoomShoot-QuakeMaps/
```
Run `fteqcc64.exe` in `BoomShoot-QuakeMaps/src`. It must say `0 warnings`. The result is `build/progs.dat`, which holds BoomShoot and this add-on together.

## Install and play
1. Make a folder beside `id1` in your Quake folder, for example `boomshoot`, and copy `build/progs.dat` into it.
2. Start the engine with `-game boomshoot`, then choose a new game, or type `map e1m1` in the console.

Other maps made for plain Quake go into `boomshoot/maps`. Maps that need a mod of their own will name objects this add-on does not know; the engine lists
them in the console and leaves them out.

## Files
| in `src` | holds |
|---|---|
| `keys.qc` | map keys and what all objects share |
| `rules.qc` | numbers, shared models and sounds |
| `arsenal.qc`, `pickups.qc` | weapons; things to pick up |
| `brushes.qc`, `volumes.qc` | doors, lifts, trains, walls; triggers and teleporters |
| `hazards.qc`, `scenery.qc` | traps, boxes, electrodes; lights and sounds |
| `levels.qc` | starts, exits, skill, episodes |
| `creatures.qc` | the monsters |

## Where it differs on purpose
Single player only. All messages, the words between episodes and the light flicker patterns are our own. Plain faults of the original are not copied.

MIT license, see `LICENSE`. Quake is a trademark of id Software; this project has no connection with them.
