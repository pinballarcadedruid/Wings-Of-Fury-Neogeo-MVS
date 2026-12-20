# Wings of Fury for Neo Geo

An unofficial Neo Geo port of the Amiga version of *Wings of Fury*. Take off from a carrier, attack enemy positions, then bring your aircraft back to the deck.

The port compiles the C game logic from [sy2002/wof-wasm](https://github.com/sy2002/wof-wasm) for the Neo Geo’s Motorola 68000. A Z80 driver handles sound through the YM2610. The build uses WebAssembly on the host to prepare music and intro screens. The finished cartridge runs directly in MAME.

**Status** — Playable in MAME on Windows. Physical Neo Geo hardware remains untested.

## What's included

- Scrolling opening story, both title logos, seven ranks and briefings for all 15 missions
- Carrier takeoff and landing with automatic landing gear and arresting cables
- Bombs, rockets and torpedoes
- Cockpit instruments, a moving map, fuel gauge, ammunition, lives and score counters
- A scrolling message strip below the gauges with mission objectives, combat bonuses and orders to return to the carrier
- A session leaderboard that resets when you restart the emulator

## Build the game

Run the commands below from the repository root. You need a local copy of the game data you have permission to use. The build supports two specific ADF images and the matching upstream source tree.

### Prerequisites

| Component | Tested configuration |
| --- | --- |
| Python | 3.11.9 with Pillow 13.0.0 |
| Node.js | 24.19.0 |
| [ngdevkit](https://github.com/dciabrin/ngdevkit) | MSYS2 UCRT64, m68k GCC 15.3.0 and Z80 tools |
| [MAME](https://www.mamedev.org/) | Windows build, required for emulation only |

The scripts expect `python` and `node` on your PATH, the toolchain under `C:\msys64\ucrt64`, and the ngdevkit Python tools in `ngdevkit\tools`. Both build modes use the port artwork in `wof-neogeo\src\art` (`opening_logo.png` and `rank_badge.png`).

### Option 1 — Build from the upstream source tree

```powershell
.\build.cmd -Source ".\wof-wasm-main"
```

The path can point directly to the folder containing `src`, `tools`, `re`, `original` and `dist\wof.html`, or to its parent if the inner folder is named `wof-wasm-main`. Running `.\build.cmd` without arguments uses the default source location above.

### Option 2 — Build from an Amiga disk image

```powershell
.\build.cmd -ADF ".\Wings of Fury.adf"
```

This mode also requires the local support archive `wof-neogeo\src\adf_support.zip`. It contains the reference core, extraction tools and files needed to reconcile differences between disk editions. Once the archive is available, the ADF build can run without a separate upstream checkout.

| Supported image | Files from disk | Files from support archive |
| --- | ---: | ---: |
| `original\wof.adf` from the reference tree | 58 | 0 |
| `Wings of Fury.adf` from the alternate edition | 49 | 9 |

The builder identifies each image by SHA-256. Renaming another disk image will not make it compatible. To regenerate the support archive locally, place both images and the matching upstream tree at the paths shown below, then run the packaging tool.

```text
Wings of Fury.adf
wof-wasm-main/wof-wasm-main/original/wof.adf
```

```powershell
python wof-neogeo/tools/pack_adf_support.py
```

### Verify the output

Each build starts in an empty temporary directory. The builder checks all six ROMs (`P1`, `M1`, `V1`, `S1`, `C1`, `C2`) and the complete ZIP against the [reference hashes](wof-neogeo/tools/rom_reference.json). A mismatch leaves the previous game archive in place.

Look for `Verified` at the end of the build. MAME uses the following files.

| File | Purpose |
| --- | --- |
| `wof-neogeo\build\wofng.zip` | Game cartridge. Keep it zipped. |
| `hash\neogeo.xml` | MAME software list containing the `wofng` entry |

Both supported ADF images and the reference source tree produced byte-identical ZIP files in the tested environment. The builder targets this specific revision, so intentional changes to the game or toolchain can trigger a hash mismatch.

## Run in MAME

Place the Windows MAME installation under `mame\` and the ngdevkit null BIOS archive at `wof-neogeo\nullbios\neogeo.zip`. From the repository root, run

```powershell
.\wof-neogeo\run.ps1
```

If PowerShell blocks local scripts, launch MAME directly from the same directory.

```powershell
.\mame\mame.exe neogeo wofng -hashpath "hash;mame\hash" -rompath "wof-neogeo\nullbios;wof-neogeo\build" -window -skip_gameinfo
```

MAME may report BIOS checksum warnings when using nullbios. To use your own MVS BIOS, place it in `mame\roms` and run `.\wof-neogeo\run.ps1 -RealBios`.

## Controls

These are Neo Geo player-one inputs. Press **Tab** in MAME to view or change your keyboard and controller bindings.

| Input | Action |
| --- | --- |
| **A** during the story | Skip to the first logo. The story also advances when the text finishes scrolling. |
| **A** on either logo | Advance one screen. Release and press again for the next logo. |
| **↑ / ↓**, then **A** | Choose and confirm a rank. |
| **A** during the briefing | Start immediately. Otherwise the briefing ends after five seconds. |
| **← / →** | Accelerate in the direction of flight or turn around. |
| **Forward + ↑** | Climb, even with the landing gear down. |
| **↑** alone | Climb with the gear retracted. When flying left with the gear fully down, begin a landing approach. |
| **↓** | Lower the nose. |
| **A** in flight | Fire the machine guns. Hold for continuous fire. |
| **B** in flight | Launch one rocket, drop one bomb or release a torpedo. Release and press again for the next shot. |
| **Start** on the results screen | Begin another game. |

**Landing tip** — Approach the carrier from the right, flying left. Wait for the wheels to extend fully, level the aircraft over the deck and hold **↑** alone. Use **← + ↑** to climb away for another pass.

## Project layout

| Path | Contents |
| --- | --- |
| [build.cmd](build.cmd) and [build.ps1](build.ps1) | Windows entry points |
| [rebuild.py](wof-neogeo/tools/rebuild.py) | Clean build, disk extraction and verification |
| [ng_core.py](wof-neogeo/tools/ng_core.py) | Neo Geo adaptations applied to a working copy of the upstream code |
| [ng_game.c](wof-neogeo/src/ng_game.c) | Display, controls, menus and HUD |
| [ng_snd.c](wof-neogeo/src/ng_snd.c) and [wofsnd.s](wof-neogeo/src/z80/wofsnd.s) | Sound commands and Z80 driver |
| [BUDOWANIE.md](BUDOWANIE.md) | Additional build notes in Polish |

## Credits and rights

*Wings of Fury* belongs to its original creators and rights holders. This is an independent fan project.

The upstream [wof-wasm project](https://github.com/sy2002/wof-wasm) licenses its code and tools under GPL-3.0-or-later. Its license excludes the original game data, including data embedded in `dist/wof.html`. See the upstream project for the full terms.

Keep disk images, extracted game assets, BIOS files, generated ROMs and local archives containing game data out of public releases unless you have permission to redistribute them. This includes `adf_support.zip` and `wofng-builder.zip`.
