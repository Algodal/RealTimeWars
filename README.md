# RTW

A small tile strategy game where both sides move at once: give your orders, press Space, and watch the
round play out. Written in [Hen](https://henlang.github.io/Manual/), drawn with [SDL3](https://libsdl.org).

**[Download the game on itch.io](https://algodal.itch.io/rtw-real-time-wars-proof-of-concept-game)** (free, Windows)

![A round about to start](screenshot.png)

`INF` is infantry, `TRK` a truck. The number is a unit's health. How to play: [HOW_TO_PLAY.txt](HOW_TO_PLAY.txt),
and every key under Controls below.

## Links

| | |
|---|---|
| [Hen on itch.io](https://algodal.itch.io/hen-programming-language) | the compiler this game is built with, ready to download |
| [Hen manual](https://henlang.github.io/Manual/) | the language |
| [Hen for VS Code](https://marketplace.visualstudio.com/items?itemName=Henlang.hen-programming-language) | syntax highlighting and editor support |
| [Algodal Parser Machine](https://algodal.itch.io/algodal-parser-machine) | the parser generator that Hen's front end is built with ([its manual](https://algodal.github.io/Algodal_Parser_Machine_Manual/)) |

## Build

You need, on Windows:

- the [Hen package](https://algodal.itch.io/hen-programming-language), 0.4.3 or newer, unpacked anywhere
- CMake 3.27 or newer, and MSYS2 with its UCRT64 GCC, Clang and Ninja in `C:/msys64`
  (heni, which reads SDL's headers, uses the C headers of both)
- SDL3's MinGW development files in `C:/Program Files (x86)/SDL3`, or `-DSDL3_ROOT=<folder>`

Say where Hen is, once, in a file `local.cmake` in this folder (git ignores it):

```
set(HEN_ROOT "C:/tools/hen-0.4.3-windows-x64-release" CACHE PATH "Unpacked Hen package" FORCE)
```

Then:

```
cmake --preset debug            # or release, static-debug, static-release
cmake --build --preset debug
build\debug\rtw.exe             # or: cmake --build --preset debug --target run
```

- `debug` has the map editor and the debug tools; `release` leaves them out.
- `static-debug` / `static-release` build SDL3 from source (git tag `SDL3_TAG`) into `rtw.exe`, with no DLL.
  To use a local checkout instead of downloading: `-DFETCHCONTENT_SOURCE_DIR_SDL3=<folder>`.
- `cmake --build --preset release --target package_game` makes the zip for players in `build/release`.

### For a browser

You also need [Emscripten](https://emscripten.org/docs/getting_started/downloads.html) in `C:/emsdk`, or change
`EMSDK` in `CMakePresets.json`. It builds SDL3 from source and links; henc still compiles the game.

```
cmake --preset web-release      # or web-debug, with the map editor and the debug tools
cmake --build --preset web-release --target run             # play it in your browser
cmake --build --preset web-release --target package_game    # the zip for itch, in build/web-release
```

The page is `web/shell.html`, and the maps are packed into the build. What is different in the code is inside
`# run if IS_ARCH_WASM`: the browser calls each frame, there is no Quit, and F11 makes the page fullscreen.
In a browser the editor cannot keep a map: what it saves is gone when the page is closed.

On itch: the kind of project is HTML, upload the zip, tick "This file will be played in the browser",
1280 x 720, with the fullscreen button. The zip for Windows can stay on the same page.

Linux is not set up yet: `external/` and `cmake/HenExternal.cmake` name Windows files.

heni writes the Hen bindings to `build/<preset>/bindings`. Import them by name,
dropping the C prefix with `.unprefix`:
`# import module "SDL_render" !(.unprefix="SDL_") as render;` then `render.RenderClear(...)`.
Point the editor's module path there.

## Adding a C library

1. `external/<name>.cmake` with a `hen_external(<name> ...)` call (see `cmake/HenExternal.cmake`
   for the options and `external/sdl3.cmake` for both a prebuilt and a from-source example).
2. `include()` it in `external/CMakeLists.txt`, after the libraries it `REQUIRES`.
3. Add `<name>` to `EXTERNALS` in `CMakeLists.txt`.

## Tests

`ctest --preset debug` runs the `# test` blocks of every rules module. A new rules module is added
to the test list in `CMakeLists.txt`.

## Controls

| Input | Does |
|---|---|
| Left click a unit | select it: the tiles it can reach light up. One at a time: give its order or let it go first |
| Move the mouse | draw its arrow, tile by tile |
| Left click a blue tile | choose where it goes; on the unit itself, stay. Then the tiles it can attack from there turn red |
| Left click a red tile | choose what it attacks from there: an enemy, or the location if there is none. Again on that enemy: its location. May be left out |
| Left click an enemy before choosing where to go | chase it: follow and attack it, round after round |
| Shift + left click lit tiles | fix the route up to that tile and draw on from there; the last tile is the one where the movement runs out |
| Esc, Ctrl + Z | undo the last choice: what to attack, where to go (each fixed tile), an order to stay, the selection. Closes a menu first |
| Backspace | cancel all of it at once: the unit loses its order and is let go |
| Right click a unit | its menu: move, attack, hold, guard, patrol, hunt, create group, add to group, remove from group (or remove joining, for a lost unit), make leader, when it shoots, and what it does when it is losing |
| Right click a tile or an enemy | its menu. With a unit selected: move here, attack, attack this tile, chase, guard this tile. Always: play the round, restart the map, choose a map, fullscreen, quit |
| F | choose what to attack from where the unit is, without moving |
| M, G, J, R, L | the same menu items, for the selected unit or the one under the cursor |
| Tab, Shift + Tab | select the next unit, or the one before. A group counts as one. No order is given or changed; a green tick marks units that have one |
| Ctrl + left click a member | make another member of the selected group the active unit |
| H | hold: take back the order of the unit and its group |
| T, then left click | guard: a unit of yours, or a tile. Esc cancels |
| U, then left click | hunt: clear the area around that tile of enemies, up to 9 tiles away, 15 for a truck. Esc cancels |
| P, then left clicks | patrol there and back through one point or more, 12 tiles in all, 24 for a truck. The way follows the cursor; Shift and left click fixes a bend without a point. Click the last point again to finish; Esc takes back a point or bend |
| 1, 2 | when it shoots: return fire, shoot on sight |
| 3, 4 | when it is losing: fall back, fight to the end |
| F2 | command the other side (debug build only) |
| Space | play the round: every unit carries out its order, and shoots by its command |
| Left click an empty tile out of reach | let go of the unit |
| Mouse wheel | zoom toward the cursor |
| WASD, arrows, middle-mouse drag | move the map |
| F3 | the map editor, and back to playing (debug build only) |
| F4 | the debug tools (debug build only) |
| F6 | the next commander for the other side, or nobody, until the map starts again (debug build only) |
| F5 | start the map again, reading its file again |
| F11 | fullscreen on and off |

### The debug tools

F4 opens and closes them, only in debug builds. They change the game being played, between two rounds; the
map file stays as it is.

| Input | Does |
|---|---|
| 1 to 9, or a click in the panel | choose a tool: give orders (play as always), heal, damage, move a unit, add a unit of either side, remove a unit |
| Left click | use it. A tile turns red where it does nothing |
| Shift + left click | heal or damage all of it at once |
| Move unit | drag the unit, or click it and then the tile |
| Ctrl + Z | take back the last change, up to 16. Giving orders again or playing a round forgets them |
| Esc | put down a unit that was picked up, or else give orders again |

While a tool is chosen hidden enemies are shown too, faded. A moved unit loses its order, and so does its
group. How much one click heals or takes is `TOOL_STEP` in `src/rules.hen`.

## The commanders

The computer leads the side you do not command. Its commander gives an order to every unit that has none
just before the round is played, and takes it back when the round is over. An order you gave with F2 stands.
It uses the same orders as you and knows only what its units have seen, so hiding and ambushes work.

| Commander | Style |
|---|---|
| Steady | in balance: attacks, two units to an enemy, keeps a third of a force of three or more back on guard, spares its wounded |
| Hammer | straight at the closest enemy with everything, and fights to the end |
| Fox | waits in hiding, strikes what comes near, likes easy prey, gets away early |

All of it is numbers in `src/commanders.hen`: how far a unit goes for an enemy, how many go after the same one, how
much a weak enemy attracts, when a unit counts as wounded, when it shoots, what it does when it is losing, how
many stay on guard, whether it searches, whether it hides. A new commander is one more line there. `RED` and
`BLUE` in the same file say who leads each side when its map does not say. A commander gives orders to groups but
does not make any yet.

## Winning

A side loses when all its units are destroyed. When both lose their last units in the same round it is a
draw. A box says who won: play again (Enter), next map (N), back to the map (Esc) or quit. The next map is the
one after this in the list of "Choose a map...", and after the last the first. Going back to the map is for looking at it; playing on is possible too. On a map with units of only one side nobody can win.

## Maps

A map is a text file in `maps/`. Right click a tile and take "Choose a map..." to play another one: the list
shows every map in the folder of the one being played, also those you save there with the editor.

`cmake --build --preset debug --target run` plays `maps/start.txt`; change
the file, press F5, and the change is there. To play another one: `build/debug/rtw.exe maps/hunt.txt`, or
`cmake --preset debug -DRTW_MAP=maps/hunt.txt` to make it the one that `run` plays.

### The map editor

F3 opens it, F3 again plays the map from its beginning. Only debug builds have it.

| Input | Does |
|---|---|
| 1 to 9, 0, or a click in the panel | choose what to paint; 0 removes units |
| left button, held | paint. A tile turns red where the choice cannot go |
| Ctrl+Z | take back the last stroke |
| Ctrl+S | save to the file named at the bottom of the screen |
| Shift+Ctrl+S | save to another file |
| Ctrl+O | open another map |
| Ctrl+N | a new map of plains, in one of three sizes (`new_maps` in `src/rules.hen`) |
| > in the panel | the next commander for blue or red |
| - and + in the panel | remove or add a column or row at that side; with Shift five at once |

A map has 1 to 64 columns and rows. What is on a removed line goes with it, and undo brings it back.

The camera moves as in the game. Closing the game, opening or starting another map, or pressing F5 with
unsaved changes asks first. Saving
writes the notes of a file together at its top. With `--target run` the file is the one in the
project's `maps/`; started any other way without a name, it is the copy beside `rtw.exe`.

### The file

| Line | Says |
|---|---|
| `rtw map 1` | the first line: this is a map, format version 1 |
| `name Forest road` | shown in the title of the window; may be left out |
| `commander red fox` | who leads that side while you do not: steady, hammer, fox or nobody. May be left out |
| `size 30 20` | columns and rows, 64 at most |
| `tile F forest` | what a letter of the map stands for: plain, road, forest, mountain or marsh |
| `map` | the rows follow, one line each |
| `unit red infantry 16 11 health 60` | side, infantry or truck, column, row. The top left tile is 0 0. The health may be left out |
| `# ...` | a note |

A file with a mistake is not played: a message names the line and what is wrong, and the map that was
there stays.

## Source

| File | What it does |
|---|---|
| `src/rules.hen` | **the numbers of the game, all in one place:** movement, terrain, range, cover, groups. Change them here |
| `src/map.hen` | the map: a grid of tiles (rules, no SDL) |
| `src/mapfile.hen` | reading a map file (rules, no SDL) |
| `src/editor.hen` | the map editor: painting, placing units, undo (rules, no SDL) |
| `src/edit_screen.hen` | what the map editor shows |
| `src/file_window.hen` | the system's windows to open and save a file |
| `src/tools.hen` | the debug tools: heal, damage, move, add, remove, undo (rules, no SDL) |
| `src/tools_screen.hen` | what the debug tools show |
| `src/path.hen` | where a unit can go, and the route the player draws (rules, no SDL) |
| `src/order.hen` | selecting a unit and giving its order (rules, no SDL) |
| `src/group.hen` | groups: members and leader (rules, no SDL) |
| `src/sight.hen` | hiding, and who sees whom (rules, no SDL) |
| `src/fire.hen` | shooting: when a unit shoots, and at whom (rules, no SDL) |
| `src/chase.hen` | chasing a target (rules, no SDL) |
| `src/cover.hen` | stepping to cover under fire (rules, no SDL) |
| `src/menu.hen` | what the unit menu offers and where (no SDL) |
| `src/round.hen` | playing a round: units moving at the same time (rules, no SDL) |
| `src/unit.hen` | the units on the map (rules, no SDL) |
| `src/commanders.hen` | **the commanders and the numbers of their styles** |
| `src/brain.hen` | how a commander thinks: whom to go for, where to search, when to wait (rules, no SDL) |
| `src/result.hen` | winning and losing, and where the box that says so has its buttons (no SDL) |
| `src/view.hen` | the camera: zoom, moving the map, pixels to tiles and back (no SDL) |
| `src/draw.hen` | all drawing |
| `src/report.hen` | logging and showing errors |
| `src/main.hen` | the window, the input and the main loop |

The design is in `planning/GameDesignDoc.md`. `planning/draft1.hen` is the first quick draft, kept
to look at; it is not built.

## License

MIT, see [LICENSE](LICENSE). SDL3 has its own: [external/SDL3-LICENSE.txt](external/SDL3-LICENSE.txt).
