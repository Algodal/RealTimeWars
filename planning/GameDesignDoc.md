# RTW: Game Design Document

The refined version of `GameDesignPrompts.md`. The prompts file is the rough work; an idea moves
through this document as it is tested. Anything here can be changed or thrown out.

| Status | Meaning |
|---|---|
| **Decided** | ruled by the designer |
| **To test** | wanted, but kept only if it plays well |
| **Later** | wanted, not designed yet |
| **Proposed** | a suggestion waiting for a yes or no |

## 1. The game

A cartoony 2D tile strategy game inspired by *Advance Wars 2*, with its own identity: its own names,
art, units and rules. **(Decided)**

The main difference: sides do not take turns attacking. You give your orders, then everything plays
out at once. **(Decided)**

## 2. The game loop

1. **Orders.** Time is stopped. Give commands to units or groups.
2. **Play out.** All units act at the same time, gliding tile by tile.
3. **Round ends** when every unit has completed its actions. Back to 1.

All **Decided**.

### Choosing a path (Decided)

- As in Advance Wars, an arrow follows the cursor tile by tile, so the player sees and chooses the
  exact route. It is never just a straight line to the goal.
- Moving back along the arrow shortens it. A route longer than the unit can move becomes the shortest
  one. The first unit moves 3 tiles, as Advance Wars infantry. **(Decided)**
- A left click gives the order, and the unit stays selected. **(Decided)**
- Exact routes: shift and left click fixes the route tile by tile. When the movement runs out, the last
  tile is the final one. A route never crosses itself. **(Decided)**
- One unit at a time: while a route is being drawn, no other unit can be selected. The unit is let go
  when its order is given and there is nothing left to do, or by hand. **(Decided)**
- The left button does one step after the other: select a unit, choose where it goes, choose what it
  attacks: an enemy, or the tile if there is none. A second click on that enemy takes its tile instead.
  **(Decided)**
- The right button always opens the menu of what is under the cursor: a unit, or a tile. **(Decided)**
- Backspace cancels all choices of the selected unit at once. **(Decided)**
- Esc or Ctrl+Z undoes the last choice: the attack, the move, each fixed tile, the selection. It never quits; Quit is
  in the menu of any tile. **(Decided)**
- During play, events may stop a unit or divert its path.

### Ending a round (Decided)

- What a unit can do in one round is limited: it moves only so far, and makes a definite number of
  attacks. This holds for every command, patrol and search and destroy included.
- A unit that has completed its actions is done. When all units are done, the round is over.

- Space plays the round. Units glide to their tiles, and no orders are taken until it is over.
  An arrow drawn but not clicked is not an order. **(Decided)**

### Units sharing the map

- Two units never end on the same tile: one cannot be sent to a tile where another stands or is
  going. **(Decided)**
- Units of the same side pass through each other. **(Decided)**

## 3. Commands

A command answers one of three questions: where do I go, when do I shoot, when do I give up. A unit
always has one answer to each, and they combine freely: 6 x 2 x 2 = 24 ways from 10 commands. There is
no split into passive and active commands. **(Decided)**

### Universal rules (Decided)

1. **Defend yourself:** a unit that is attacked shoots back if it can, whatever its commands.
2. **Use cover:** a unit under fire steps to better cover, up to 1 tile. One following a drawn path
   stays on it, and one sent to attack stays and attacks.
3. **Self-preservation:** a unit that is losing breaks off and escapes. Only "fight to the end" turns
   this off.

### Where do I go?

| Command | What it does | Ends | Status |
|---|---|---|---|
| Hold (default) | stays at its position, at most 1 tile away for cover | when told otherwise | built |
| Move | follows the drawn path | on arrival, then Hold | built |
| Chase | chases one enemy and attacks it. It keeps chasing in the next rounds | when it is destroyed, then Hold | built |
| Guard | stays within 2 tiles of a unit or place, and attacks what threatens it | when cancelled, or what it guards is lost, then Hold | built |
| Patrol | walks a route back and forth | when told otherwise, or it falls back | built |
| Hunt | searches an area for enemies and attacks them, hidden if it can | when told otherwise, or it falls back | built |

How moving works:
- Units pass through friends, and through enemies that cross their way or stand on it. **(Decided)**
- Enemies stop each other only when they run head-on into one another, or want to finish on one tile.
  **(Decided)**
- Head-on, both go round, each on its right side, if they have the movement. If not, they get as close
  to their goal as they can, or stop. **(Decided)**
- The tile both want goes to the first one there. If they would arrive together, neither gets it.
  **(Decided)**
- One that was stopped may use the movement it has left to step to cover. The player cannot use what is
  left once the round begins. **(Decided)**

How attacking after a move works **(Decided)**:
- An order is made of two choices: where to go (the same place is fine), then what to attack from there:
  an enemy *or* a location, never both. The second may be left out. **(Decided)**
- The unit keeps its shot for that attack, and makes it once its move is over. It still shoots back when
  it is attacked on the way.
- Pushed off course, it still attacks its choice if that is in range. If not, or if it chose nothing, it
  shoots by its command. **(Decided)**
- A location: whoever is on it is hit, seen or not. The unit waits for an enemy to come there; when all
  moves are over and nobody came, it fires all the same. That shot is wasted and gives it away.
- A click on a hidden enemy attacks the location, so that it is not given away.
- In a group everybody gets the attack; those out of range shoot by their command.
- It is for one round and one shot. To follow an enemy round after round is Chase.
- All goals and attacks chosen are drawn on the map, like a military plan, and then the round plays it
  out. **(Decided)**

How Tab works **(To test)**:
- Tab selects the next unit, Shift and Tab the one before, whether it has an order or not. It never gives
  or changes an order. A group counts as one. **(Decided)**
- The map moves when that unit is not on the screen.
- A green tick marks every unit that has its order. To stay is an order too, and so is Hold. Chase and
  Guard, Patrol and Hunt last over the rounds; all others end with the round.

Later: attacks that need no enemy and stay for some time, like flames that block a tile, and attacks that
cover several tiles. **(Later)**

How Chase works **(Decided)**:
- Select a unit and click an enemy at any distance, before choosing where to go, or use the menu of the
  enemy. The whole group chases it.
- It goes by the shortest way to the nearest free tile it can shoot from, 2 tiles away. It looks again on
  every tile, so it follows an enemy that moves.
- It moves no more than its movement in a round and carries on in the next one.
- It attacks its target whatever its shooting command. Other enemies only under that command.
- Undo or Hold takes the chase back. A new order replaces it.

How Guard works **(Decided)**:
- Select a unit, press T, and click a unit of yours or a tile, at any distance. The whole group guards it.
- It stays within 2 tiles, and follows a unit that moves.
- When an enemy it sees comes within 4 tiles of what it guards, it goes to where it can shoot at that
  enemy, but still not further than 2 tiles from what it guards. It attacks whatever its shooting
  command.
- Losing and falling back ends it. When what it guards is destroyed, it says so and holds.

How Patrol works **(To test)**:
- Select a unit, press P, and click one point or more. The route starts where the unit stands. Click the
  last point again to finish; with no tiles left it finishes by itself.
- The whole route has 12 tiles for infantry and 24 for a truck, and its points share them. A truck in a
  group with infantry has 12. Tiles are counted, not movement, and the
  number left is shown at the cursor. **(Decided)**
- The route follows the cursor exactly. Shift and click fixes a bend without making a point.
  **(Decided)**
- Esc takes back a point or bend, Backspace everything.
- It walks there and back, round after round, with its normal movement. It can turn round within a round.
- It attacks what its shooting command allows, one attack a round, and does not chase.
- Pushed off its route, it goes back to it and on in the same direction.
- In a group the leader walks the route and the others stay next to it, at the pace of the group. If the
  leader is lost, the next one goes on.
- A new order or falling back ends it.

How Hunt works **(Decided)**:
- Select a unit, press U, and click the middle of the area. It covers 5 tiles around it.
- It goes for the closest enemy it sees in the area and attacks it, whatever its shooting command.
- With none in sight it searches: everybody on open ground is seen, so it looks into every forest and marsh
  of the area, the nearest first, from the tile beside it. When all are done it starts again.
- With nothing to search it waits in the area, in a hiding place if there is one.
- When the enemy it is after hides, it goes to where it was last seen, and searches on from there.
- The middle of the area is at most 9 tiles from the unit, 15 for a truck. The area follows the
  cursor and stops there. A click on the area gives the order; a click outside it ends the choosing.
- It does not follow an enemy out of the area. That is Chase.
- Of two ways as short it takes the one through forest or marsh. It makes no detour to hide.
- A group hunts as one: the leader searches, the others stay next to it, and all attack what it finds.
- A new order or falling back ends it.
- Hunters nearby that gather before they attack: left out until this is tried. **(Later)**

### When do I shoot?

Stays until changed. A group has one answer, and a unit that joins takes it over. **(Decided)**

| Command | What it does |
|---|---|
| Return fire (default) | when attacked, or at an enemy next to it |
| Shoot on sight | at any enemy in range |

- **Ambush is automatic, not a command:** a hidden unit under return fire that did not move this round
  strikes first when an enemy comes next to it. So hiding is a choice: wait for the first strike, or
  shoot on sight from 2 tiles and be seen. **(Decided)**
- Under return fire a unit does not chase; when they are apart again it stops. **(Decided)**
- Guard, Chase and Hunt may always attack the enemies they are after.
- Every shot is seen flying, and the round waits until the last one has landed. **(Decided)**
- **The first step is free:** a unit that moves when the round begins neither shoots nor is shot at until
  it has made its first step. So stepping out of range works, and is the only way a shot does not come.
  Running past enemies stays dangerous. **(Decided)**
- "In range" is a matter of the weapon: each has a nearest and a farthest distance. One made for long
  range cannot shoot at what is close, nor shoot back at it. **(Decided)**
- One attack a round, plus one shot back. Units shoot while they move. **(Decided)**

### When do I give up?

Stays until changed. A group has one answer, and a unit that joins takes it over. A unit is losing
when its health is 30 or less. **(Decided)**

| | Fall back (default) | Fight to the end |
|---|---|---|
| Losing | drops its order and retreats up to 3 tiles: out of range, as far as it can. Cover or a hiding place is worth stopping 1 tile earlier for | keeps its order. On Hold it goes up to 2 tiles, to better cover it can still shoot from |
| Afterwards | alerts the player and holds there | keeps fighting, never leaves the area |
| Nothing better near | gets as far away as it can | stands and fights |

- It breaks off when it is hit, once a round, if an enemy it sees could reach it. **(Decided)**
- It uses the movement it has left. If that is too little to get out of range, it goes on in the next
  round, unless it is given an order. **(Decided)**
- It never goes nearer to the enemy or past one. It leaves its group behind if it must. **(Decided)**
- Being outnumbered 2 to 1 may count as losing too. Left out until health alone is tried. **(Later)**

### Whom do I shoot? (Decided, automatic)

In this order: the enemy it was told to attack or chase; one its group can destroy right now, all together; the
one it can destroy in the fewest shots, which depends on health and cover; the closest.

- Groups concentrate their fire: once enough shots are aimed at an enemy to destroy it, the others take
  the next one, or hold their fire when there is none. A member that cannot reach it shoots at its own
  best choice. **(Decided)**
- Under return fire: enemies next to it, and those that attacked a member of its group. **(Decided)**
- When several attack it, it shoots back at the one it can destroy in the fewest shots. **(Decided)**
- Units that are not in a group do not wait for each other: two may shoot at one enemy where one shot
  was enough. **(Decided)**

### Battles

- No luck and no accuracy: every shot hits. **(Decided)**
- Shots are exchanged: the attackers shoot, the target shoots back at one of them, and then all damage
  lands together. A unit gets its shot in before it is destroyed; the rest of its actions are lost.
  Two units can destroy each other. **(Decided)**
- A shot back does 75% of the damage of an attack, so attacking first pays. **(Decided)**
- An ambush is the exception: the first strike lands before the enemy can shoot back. **(Decided)**
- A destroyed unit leaves the map and its group. A unit that chased it holds. **(Decided)**
- A damaged unit still shoots at full strength.
- The expected damage can be shown before an order is given.
- Artillery aims at a tile, not a unit: the shell lands at the end of the round and hits whoever is there.
  Moving dodges it, and a forest can be shelled on suspicion. Getting close to it is another way to
  safety. Other weapons target units only. **(Later)**

First numbers, to tune by playing:

| What | Value |
|---|---|
| Movement in a round, escaping included | 3 tiles |
| Sight | 5 tiles |
| Machine gun range | 0 to 2 tiles |
| Next to, for return fire and ambush | 1 tile |
| Health | 100 |
| Machine gun damage | 40: 3 shots to destroy on plains, 4 in forest, 5 on a mountain |
| Shot back | 75% of the damage of an attack |
| Cover | 10% less damage a point: plains and road 0, marsh 1, forest 2, mountain 4 |
| Losing | health 30 or less |
| Guard | stays within 2 tiles; reacts to enemies within 4 tiles of what it guards |
| Patrol route | up to 12 tiles, a truck 24, shared by all its points |
| Hunt area | 5 tiles around the chosen point, set for each kind of unit |

### Terrain, cover and hiding

- Terrain works much like in Advance Wars: what a tile costs depends on the kind of unit.
- Movement in a round is spent on the tiles entered. Infantry has 3, a truck 6. **(Decided)**

  | | Road | Plains | Forest | Marsh | Mountain |
  |---|---|---|---|---|---|
  | Infantry | 1 | 1 | 1 | 2 | 2 |
  | Truck | 1 | 2 | 3 | 3 | cannot enter |

- Slow ground looks slow: a whole move takes 1 second for every unit. **(Decided)**
- Every number of the game is in one file, `src/rules.hen`, to be easy to change. **(Decided)**
- A unit on Hold that is attacked shoots back and steps to a tile next to it with more cover, if it has
  the movement. It never steps nearer to an enemy it sees, never goes more than 1 tile from the position its last order took it to, and never
  breaks up its group. A unit on Move or Chase keeps to its order. **(Decided)**
- Forest and mountain give cover. Marsh gives very little, for trucks too, but they can hide in it.
- No fog of war for now: the whole map is seen. **(Decided)**
- A unit in forest or marsh is hidden: the enemy sees it only from the next tile. Diagonal is 2 tiles
  away. What one unit sees, its whole side sees. **(Decided)**
- What is not seen cannot be targeted or shot. **(Decided)**
- Shooting, also shooting back, gives a unit away for that round and the next, or until it moves: one that
  goes to other ground it can hide in is hidden again. **(To test)**
- Units do not avoid a tile because a hidden enemy is on it: they cannot know.
- When a target hides, the chase goes to where it was last seen. If it is not found there, the chase
  ends with a message and the unit holds. **(Decided)**
- An order onto a tile with a hidden enemy is not refused, as that would give it away. The unit stops
  next to it. **(Decided)**
- Your own hidden units are drawn faded.
- A unit told what to attack does not step to cover in that round, nor does one that has attacked from
  where it was sent. One sent somewhere that is shot at without attacking may, with what it has left.
  Falling back when losing still comes first. **(Decided)**
- Every step, to cover and falling back too, is paid from the unit's movement for the round and goes at
  its normal speed. Without enough movement left it does not happen. **(Decided)**
- A unit that falls back still shoots back when attacked, but makes no attack of its own in that round.
  **(Decided)**
- A unit reacts to a shot when it has landed, not while it flies. **(Decided)**

### Winning and losing

- A side loses when all its units are destroyed. It is checked at the end of a round. **(Decided)**
- Both sides losing their last units in the same round is a draw. **(Decided)**
- Capturing or destroying a base as another way to win comes with the bases. **(Later)**

### Enemy commanders

- The computer has several commanders, each with its own style. How they think is one module, their styles
  are numbers in another, so a new commander needs no new code. **(Decided)**
- The first three are Steady (balanced), Hammer (all-out attack) and Fox (hides and ambushes). **(To test)**
- A commander gives the same orders a player can give, and knows only what its side has seen. It does not
  look at the player's orders for the round. **(To test)**
- It thinks before every round: go for an enemy it sees, else search where one was seen last or could hide,
  else wait. Some units may stay on guard, and wounded ones may be kept back. **(To test)**
- Each map can name the commander of each side, in its file or in the map editor. Without a name it is the
  default, Steady for red. **(To test)**
- Units near each other go as a group, by the player's rules: Hammer makes groups of up to 6, Steady pairs,
  and Fox sends everyone alone. Units on guard and wounded ones that are kept back leave their group.
  Units do not walk to each other to make a group. **(To test)**
- Making patrols. **(Later)**

### Testing without enemy AI

There are two sides, blue and red. F2 switches the side being commanded. This is an aid for the debug
mode, and is left out of the released game.

The debug tools (F4) heal, damage, move, add and remove units between two rounds, with undo. They show
hidden enemies while they are used. **(Decided)**

### Groups

- A group of units takes orders as if it were one unit; positioning is automatic. **(Decided)**
- A right click on a unit opens its menu: move, attack, hold, guard, create group, add to group,
  remove from group, make leader. What does not apply is grey. Each has a key too. **(Decided)**
- A group has 1 to 6 members. The first one leads, and any member can be made leader. When the leader
  leaves, the next member leads. **(Decided)**
- To join, a unit must be within 2 tiles, as walked, of any member. **(Decided)**
- Every group has its own shade. Selecting a member selects the whole group; the unit clicked is the
  active one, and ctrl and click changes it. **(Decided)**
- Orders are given to the active unit, which goes as far as its own movement allows. The others take
  the same route, each from its own place, as far as they can: to the end of their movement, or to the
  last tile where they may stop. No two end on one tile. **(Decided)**
- A group holds together while every member is within 2 tiles of another, in a chain that reaches the
  leader. Members cut off leave when the round ends, with an alert for 3 seconds. The same happens at
  once when removing a member breaks the chain. **(Decided)**
- A truck in a group with infantry keeps their pace: it goes no further in a round than they can, and
  arrives with them. Falling back too. Alone or with other trucks it goes at its own. **(Decided)**
- When a leader falls back and gets cut off, the first member that stayed leads, and the old leader is
  the one that leaves. It joins again when it is near, as a member. **(Decided)**
- While the target is being chosen, a red "!" marks every unit that would leave this way. **(Decided)**
- A unit that left this way is lost: when a round ends and it is near its old group again, it joins by
  itself, if there is room. "Remove joining" in its menu stops that. One removed by hand is not
  lost. **(Decided)**
- Adding or removing a member takes back the group's order. **(Decided)**
- Its units work together, cover each other's weaknesses and attack together. **(To test)**

## 4. World and units

### Map and screen size

- The game is for PC; a typical laptop screen is the base. **(Decided)**
- 15 x 10 tiles is what Advance Wars 2 shows on the GBA. On a PC it looks small. **(Tried: too small)**
- The game is drawn as 1920 x 1080 and scaled to the window. It always keeps its 16:9 shape; bars fill
  what is left over. The window can be resized, opens maximized, and F11 is fullscreen. **(Decided)**
- Zoom, in tiles across the screen: 20 x 11 to start, 13 x 7 closest, 40 x 22 farthest, or the whole
  map if that is sooner. The wheel zooms toward the cursor. **(Decided)**
- WASD, the arrow keys or a middle-mouse drag move the map. **(Decided)**
- One unit stands on one tile. Its picture may be taller than the tile, as buildings and mountains are
  in Advance Wars. A few special things, such as a boss or a large base, could cover several tiles.
  **(Proposed)**
- Art at 128 x 128 pixels a tile is sharp at 1080p; 4K needs about 256 x 256. **(Proposed)**
- Maps can be larger than the screen, up to 64 x 64 tiles. The test map is 30 x 20. **(Decided)**

| Feature | Status |
|---|---|
| Terrain and map features | Later |
| More units, friend and foe | Later |
| Fuel for vehicles | Later |
| Food for infantry and vehicle crews | Later |
| Vehicle maintenance: a vehicle can break down at random | Later |
| Building bases, not only capturing them | Later |
| Base destroyer | Later |

## 5. Tools and modes

| Mode | Debug build | Release build |
|---|---|---|
| Debug mode: testing and quick changes | yes | compiled out |
| Developer map editor | yes | compiled out |
| Player map editor, unlocked by clearing the game | yes | yes |

Maps are text files: readable, easy to change by hand, and git shows what changed. The letters are explained
in the file and the format has a version, so that old maps go on working. README.md describes it. **(Decided)**

The menu of a tile lists the maps in the folder of the one being played, to choose another. **(To test)**

**Decided.** Both editors share one core; the developer-only parts are what release leaves out.

## 6. Art and sound

- Placeholder shapes first; the designer sources the final cartoony art. **(Decided)**
- Downloaded placeholders must have a licence that allows it (CC0 preferred), and their source is recorded.
- Audio is low priority.
- 2D now. The rules never depend on drawing, so a later move to 3D would replace only the drawing.

## 7. How it is built

- Written in Hen, on SDL3 and its 2D renderer.
- **Modules:** game rules (map, unit, path, command, round) never call SDL, so they are tested
  without a window. Drawing and input are separate modules.
- **Tests first**, using Hen's `# test` blocks and `henc --test`.
- One small feature at a time, reviewed before the next. Refactoring is expected.
- **Git:** `main` always runs. `feature/<name>` for planned work, `test/<name>` for ideas that may be
  thrown away. An idea is merged only once kept, and this document is updated with the result.
- Every failure is reported. One that stops the game is logged, shown in a message box and ends with
  exit code 1; any other is logged as a warning, once.
- Problems with Hen or its tools are written up in the Hen Compiler project.

## 8. Libraries

Each is added only when the feature that needs it begins.

### Use

| Library | For | When |
|---|---|---|
| SDL3 | window, input, 2D drawing, files, threads, logging, timing | now; installed |
| SDL3_image | loading PNG art | with the first art; installed |
| SDL3_ttf | real fonts (SDL3's debug text is enough until then) | menus; not installed |
| SDL3_mixer | sound and music | audio; not installed |
| APM (Algodal Parser Machine) | generating the JSON parser | saving maps |
| Free Texture Packer | sprite sheets; its command-line version is the npm package `free-tex-packer-cli` | with real art; the desktop app is installed |

APM notes: it ships a `json.apm` sample to start from. It generates C and has no Hen binding, so the
parser would be built as C and imported through heni. It only reads JSON; the writer would be a small
Hen module.

### Maybe

| Library | Why wait |
|---|---|
| Dear ImGui through a C interface (new suggestion) | quick panels for debug mode. C++, so it needs its C binding. Debug builds only |
| clay | UI layout for menus and the editor. Its C interface relies on macros, which may not import into Hen. Try it when menus begin |
| flecs | entity system; more than a few dozen units on a grid need. Reconsider if unit code gets tangled |
| cJSON | fallback if the APM parser does not work out |
| tmx | loads maps from the Tiled editor; we are building our own editor and format |
| zip | packing player maps for sharing |
| SDL_net, librg | only if multiplayer is ever wanted |
| SDL_shadercross, slang | only if we write our own shaders |

### Reject

| Library | Reason |
|---|---|
| tinydir, cwalk, tinycthread, clog, spdlog, miniaudio, SDL_input | SDL3 or its companion libraries cover it |
| harfbuzz, fribidi, fontconfig | SDL3_ttf covers the text we need; fonts ship with the game |
| M\*LIB, libmap, libpool, easy_memory | Hen's templates, fixed arrays and heap module cover it |
| debug, adjust.h | C macro tools. Hen has asserts and debug info; live tuning belongs in our debug mode |
| gf | a debugger for Linux; we develop on Windows |
| argtable3 | the game needs almost no command line |
| gravity | no scripting language needed; levels are data |
| FFmpeg | very large; no video planned |
| box3d | no physics in a tile game |
| glm | C++ 3D maths; not needed for 2D |
| render_lib, vk-toolkit, Vulkan2D, SaschaWillems/Vulkan, DiligentEngine, The-Forge, Kha, ogre, ogre-next, bgfx, Vookoo, Vulkan-Engine, Acid | graphics engines, wrappers and samples; the SDL3 renderer does this job |
| machineid | nothing needs to identify the player's machine |
| awesome-c-preprocessor, awesome-graphics-libraries, snake-game | reading material, not libraries |

## 9. Roadmap

The game loop comes first, as small as possible.

| # | Goal | State |
|---|---|---|
| 1 | Blank map | done |
| 2 | One unit, selectable | done |
| 3 | Camera: window, zoom, moving the map | done |
| 4 | Path arrow and exact routes | done |
| 5 | Play the round: the unit follows its path, then the round ends. **The loop works here** | done |
| 6 | Several units with their own commands, moving at once | done |
| 7 | One against one: Hold and Move, combined with the three shooting commands | done |
| 8 | Groups: creating, moving as one, leaving and rejoining | done |
| 9 | Chase: follow and attack one enemy | done |
| 10 | Terrain: movement and cover | done |
| 11 | Hiding in forest and marsh, automatic ambush | done |
| 12 | Battles: machine gun, health, fall back and fight to the end, groups concentrating fire; tested on terrain | done |
| 13 | Guard, then Patrol, then Hunt | done |
| 14 | Saved maps (done), developer map editor (done), debug tools (done) | |
| 15 | Winning and losing (done), enemy commanders: the first three (to test) | |
| 16 | Fuel, food, maintenance, bases: one at a time | |
| 17 | Campaign, then the player map editor | |

Art and sound can arrive at any point.

## 10. Open questions

None blocking. How far each unit moves and how often it attacks are set when those features are built.
