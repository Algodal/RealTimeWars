# RTW

## Build

```
cmake --preset debug            # or release, static-debug, static-release
cmake --build --preset debug
build\debug\rtw.exe             # or: cmake --build --preset debug --target run
```

- `debug` / `release`: SDL3 and SDL3_image as DLLs from `C:/Program Files (x86)`, copied beside `rtw.exe`.
- `static-debug` / `static-release`: SDL3 and SDL3_image built from source (git tags `SDL3_TAG`,
  `SDL3_IMAGE_TAG`) into `.a` files and linked into `rtw.exe`; no SDL DLLs. To build from a local
  checkout instead of downloading: `-DFETCHCONTENT_SOURCE_DIR_SDL3=<dir>`.

heni writes the Hen bindings to `build/<preset>/bindings`. Import them by name,
dropping the C prefix with `.unprefix`:
`# import module "SDL_render" !(.unprefix="SDL_") as render;` then `render.RenderClear(...)`.
Point the editor's module path there.

The Hen toolchain is `HEN_ROOT` in `CMakePresets.json` (an unpacked Hen package).

## Adding a C library

1. `external/<name>.cmake` with a `hen_external(<name> ...)` call (see `cmake/HenExternal.cmake`
   for the options and `external/sdl3*.cmake` for both a prebuilt and a from-source example).
2. `include()` it in `external/CMakeLists.txt`, after the libraries it `REQUIRES`.
3. Add `<name>` to `EXTERNALS` in `CMakeLists.txt`.

## The prototype

All of it is `src/main.hen`; the numbers to tune are at the top. You are blue. Click a unit, pick an
order, click a blue tile (go there) or a red unit (target), then SPACE plays 6 seconds and stops for
new orders. TAB switches to live play with no stops. Circle = infantry, triangle = recon,
square = tank, diamond = artillery.
