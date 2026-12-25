# Game Design Prompts

- I design my game here
- you assist by implementing.
- implement step by step and i review

---

- use Hen
- if any issue with Hen or any of its tools, u can document in the Compiler project and I can review when I am working on the compiler improvements
- if u dont rememeber how hen work you can always use its manual

C:\Users\alric\projects\HEN

---

This project

C:\Users\alric\projects\GAMES\RTW

I am creating a inspired game from the GBA Advance Wars 2

- i am looking for cartoony vibe and graphics (I will source the graphics)
- for now, we can use placeholder art or shapes.
- the game style will be similar to advance wars the only difference is that the units do not attack on a turn and then the enemy attacks on a turn.  We give our orders and then everything plays out.
- the goal is to have a built in map editor
- debug mode for testing and making quick changes - built in
- the 2 mode above must be compiled out in release mode. except for the map editor which a user version will be included in which when the user clears the game they will be given the option to make their own maps.

---

- never try to oneshot anything or the whole game
- build feature by feature, modular by modular
- new addition my require refactoring - that is ok. it is apart of the process.
- modular programming
- test driven programming

---

- start out building a blank canvas (map).
- have one unit
- test out movement, passive commands, group commands, individual commands.
- incrementally add, map features, terrain and more units (friends and foe)

---

take from advance wars - we are almost making a clone
but not, we making it our own game

---

i like the initial demo but the commands and the targetting i may want to change how it works

- we need passive command, these are built-in, u select one that controls how units behave when u are not directly instructing them: 
    - retaliate : if enemy attack, fight back or flee if unable or decimated
    - recover : if enemy attack take cover, hide and wait for instructions
    - more ??? (any time i say more ??? i am asking if u have any other ideas - u are NOT required to have any. only contribute idea if it is meaningful and not because i ask)

direct commands:

- patrol (guard an area) / guard (guard a unit or building)
- search and destroy - actively look for enemies
- target - target a specific enemy or infrastructure
- march - move forward (combine with other instructions on what to do when encounter enemy or infrastructure)
    - fight if greater - if u are equal or stronger force, fight, if not retreat
    - fight to the end

---

we have fuel for vehicles

---

unique features

- food for infantry and solders operating vehicle
- vehicle maintenance (random vehicle can break down)
- build bases (dont need to capture existing bases)
- base destroyer
- grouping. we group several units under a single group of units and can give orders to that group. those units work together as one, balancing weaknesses and attacking together


---

- game loop first before any feature
- minimalist first before any complex feature or additional features
- everything i give is rejectable
- every design idea may change, thrown out or new ideas may be added
- one thing at a time.
- this file is my rough work idea.
- you are to create a new file "GameDesignDoc.md" more polish and update it as game design idea changes. u read my ideas here and then refine the other gamedesigndoc after we test the ideas if we keep it or not. use git and branches for fast test, quick undo, feature branch, cherrypick etc.

---

We are using SDL3 (imported with hen) and using SDL3 renderer
we are making it a 2D game (if asset an issue could possibly change to 3D (more assets) should not be a problem because switch advance wars reboot is 3d so that can give ideas)
If u need to parse anything using my parser generator Algodal Parser Machine: C:\Users\alric\Documents\Applications\apm-0.41.0-alpha-windows-x64 , manual: C:\Users\alric\projects\Algodal_Parser_Machine_Manual

use SDL3 (other SDL3 libraries like images, mixer, net (not needed rn)) for everything,

sound, graphics, input, io, etc

i have this software installed on my system, if a console version exist, u can use it for texture packing: https://github.com/odrick/free-tex-packer

use apm to generate a json parser.

dont worry about audio too much for now
but feel free to download placeholder art, sound, music, etc

---

so ur first job,
is to create the refine plan.
con  the console screen show me the next steps
try to predict which libraries we might need

we already know we using sdl3 

i will give u a list of other libraries to choose from.
this is my list, but if u have other list u want to suggest then go ahead and i will review.

i prioritize c libraries but there are some useful cplusplus libraries. if they have a complete c interface (or we can generate) one we can consider them.

some libraries are for some frame work or style feel free to reject. i am just dumping a list of libraries. if we dont need something because sdl provides feel free to reject. info my contain errors or redundancy cos i am just dumping.


SanderMertens / flecs
A fast entity component system (ECS) for C & C++
 C  8,913  648 Updated yesterday
marcobambini / gravity
Gravity Programming Language
 C  4,602  240 Updated on Nov 16
cxong / tinydir
Lightweight, portable and easy to integrate C directory and file reader
 C  875  132 Updated on Feb 27, 2024
baylej / tmx
C tmx map loader
 C  289  63 Updated on Jan 25
DaveGamble / cJSON
Ultralightweight JSON parser in ANSI C
 C  13,148  3,593 Updated on Sep 15
zpl-c / librg
🚀 Making multi-player gamedev simpler since 2017
 C  1,527  44 Updated on Nov 20
tinycthread / tinycthread
Small, portable implementation of the C11 threads API
 C  1,050  131 Updated on Dec 30, 2023
kuba-- / zip
A portable, simple zip library written in C
 C  1,619  309 Updated 3 weeks ago
likle / cwalk
Path library for C/C++. Cross-Platform for Linux, FreeBSD, Windows and MacOS. Supports UNIX and Windows path styles on those platforms.
 C  341  53 Updated on Nov 7, 2024
argtable / argtable3
A single-file, ANSI C, command-line parsing library that parses GNU-style command-line options.
 C  453  68 Updated on Oct 5
harfbuzz / harfbuzz
HarfBuzz text shaping engine
 C++  6,325  874 Updated 2 hours ago
behdad / fontconfig
FontConfig
 C  47  16 Updated on Oct 24, 2018
fribidi / fribidi
GNU FriBidi
 C  453  133 Updated on Oct 29
FFmpeg / FFmpeg
Mirror of https://git.ffmpeg.org/ffmpeg.git
 C  70,369  15,156 Updated 1 hour ago
esneider / debug
Debugging like a sir (in C)
 C  287  16 Updated on Mar 30, 2015
P-p-H-d / mlib
M*LIB is a library of generic and type safe containers / data structures in pure C language (C99 / C11) for a wide collection of container (comparable to the C++ STL).
 C  1,166  100 Updated on Oct 18
nicbarker / clay
High performance UI layout library in C.
 C  18,577  755 Updated on May 19
hirrolot / awesome-c-preprocessor
A list of awesome C preprocessor stuff
 421  16 Updated on Jul 17, 2025
mackron / miniaudio
Audio playback and capture library written in C, in a single source file.
 C  7,828  675 Updated on Nov 24
briandowns / libmap
A simple map implementation in C
 C  8 Updated on Dec 11, 2024
bi3mer / adjust.h
A simple single header library written in c99 for adjusting hardcoded parameters while debugging and fiddling around with values.
 C  266  13 Updated on Dec 28, 2025
nakst / gf
A GDB frontend for Lïnux.
 Objective-C  3,585  114 Updated on Jun 16
erincatto / box3d
Box3D is a 3D physics engine for games
 C  6,942  417 Updated 3 days ago
8dcc / libpool
Tiny (ANSI) C library for pool allocation
 C  51  1 Updated on Feb 11
EasyMem / easy_memory
A strictly typed, platform-agnostic, and safe memory management system for C. Features arbitrary alignment, triple-key LLRB tree, and zero-dependency bare-metal support.
 C  49  3 Updated on Jul 25
0xA1M / clog
clog is a lightweight, single-header C logging library with colorful, thread-safe, context-rich output. It supports log levels, optional timestamps and locations, and multiple color modes (ANSI/Win…

8dcc / libpool
Tiny (ANSI) C library for pool allocation

mjansson / render_lib
Rendering library for 2D/3D graphics
 C  26  5 Updated on Jul 15
MrSinho / vk-toolkit
A small set of libraries and examples to assist writing high-performance C/C++ Vulkan applications.
 C  41  2 Updated last month
PaoloMazzon / Vulkan2D
2D renderer written in C utilizing Vulkan
 C  244  23 Updated 5 days ago
SaschaWillems / Vulkan
C++ examples for the Vulkan graphics API
 GLSL  12,255  2,243 Updated last month
jslee02 / awesome-graphics-libraries
😎 A curated list of 3D graphics libraries and resources
 Python  552  41 Updated 10 hours ago
DiligentGraphics / DiligentEngine
A modern cross-platform low-level graphics library and rendering framework
 Batchfile  4,558  395 Updated 41 minutes ago
ConfettiFX / The-Forge
The Forge Cross-Platform Framework PC Windows, Steamdeck (native), Ray Tracing, macOS / iOS, Android, XBOX, PS4, PS5, Switch, Quest 2
 C++  5,927  601 Updated 3 days ago
Kode / Kha
Ultra-portable, high performance, open source multimedia framework.
 C  1,643  172 Updated yesterday
OGRECave / ogre
high-performance rendering backend (C++, Python, C#, Java)
 C++  4,724  1,054 Updated 6 hours ago
OGRECave / ogre-next
scene-oriented, flexible 3D C++ engine
 C++  1,419  296 Updated last week
bkaradzic / bgfx
Cross-platform, graphics API agnostic, "Bring Your Own Engine/Framework" style rendering library.
 C++  17,769  2,186 Updated 11 hours ago
andy-thomason / Vookoo
A set of utilities for taking the pain out of Vulkan in header only modern C++
 C++  540  52 Updated on Jun 3, 2024
AEspinosaDev / Vulkan-Engine
C++ Vulkan based easy to use 3D Library
 C++  40  3 Updated on Oct 31
EQMG / Acid
A high speed C++17 Vulkan game engine
 C++  2,035  165 Updated on Sep 21, 2023
erincatto / box3d
Box3D is a 3D physics engine for games

mackron / miniaudio
Audio playback and capture library written in C, in a single source file.
 C  7,828  675 Updated on Nov 24

 libsdl-org / SDL_net
A simple, cross-platform wrapper over TCP/IP sockets.
 C  381  89 Updated 2 weeks ago
libsdl-org / SDL_mixer
An audio mixer that supports various file formats for Simple Directmedia Layer.
 C  773  250 Updated yesterday
libsdl-org / SDL_image
Image decoding for many popular formats for Simple Directmedia Layer.
 C  1,012  303 Updated 2 weeks ago
libsdl-org / SDL_ttf
Support for TrueType (.ttf) font files with Simple Directmedia Layer.
 C  773  234 Updated 2 weeks ago
libsdl-org / SDL
Simple DirectMedia Layer
 C  17,285  3,262 Updated 9 minutes ago
TheJosh / SDL_input
A basic SDL input wrapper for supporting dynamic control reassignments
 C  4 Updated on Jun 11, 2015
libsdl-org / SDL_shadercross
Shader translation library for SDL's GPU API.
 C  522  105 Updated last week
Footer

necromyhan / snake-game
Snake game remake using SDL3

shader-slang / slang
Making it easier to work with shaders

esneider / debug
Debugging like a sir (in C)

g-truc / glm
Forked from icaven/glm
OpenGL Mathematics (GLM)

gabime / spdlog
Fast C++ logging library.

zpl-c / librg
🚀 Making multi-player gamedev simpler since 2017

tarik02 / machineid
C++ library to get unique machine id.
 
