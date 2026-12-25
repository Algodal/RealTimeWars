# SDL3_image. Follows SDL3_LINKAGE: a DLL SDL3_image would bring its own
# SDL3.dll next to a static SDL3, two SDLs in one game.
#   shared  the install at SDL3_IMAGE_ROOT; SDL3_image.dll is copied beside the game
#   static  built from source (SDL3_IMAGE_TAG, or -DFETCHCONTENT_SOURCE_DIR_SDL3_IMAGE=<checkout>),
#           with its built-in stb_image loaders (PNG, JPG, BMP, ...), no extra DLLs
set(SDL3_IMAGE_ROOT "C:/Program Files (x86)/SDL3_image" CACHE PATH "SDL3_image install prefix, shared mode")
set(SDL3_IMAGE_TAG "release-3.4.10" CACHE STRING "SDL3_image git tag built in static mode")

if(SDL3_LINKAGE STREQUAL "shared")
    hen_external(sdl3_image
        ROOT     "${SDL3_IMAGE_ROOT}"
        HEADERS  SDL3_image/SDL_image.h
        LIBS     lib/libSDL3_image.dll.a
        DLLS     bin/SDL3_image.dll
        REQUIRES sdl3)
else()
    include(FetchContent)
    set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
    set(SDLIMAGE_VENDORED OFF CACHE BOOL "" FORCE)
    set(SDLIMAGE_SAMPLES OFF CACHE BOOL "" FORCE)
    set(SDLIMAGE_TESTS OFF CACHE BOOL "" FORCE)
    set(SDLIMAGE_INSTALL OFF CACHE BOOL "" FORCE)
    set(SDLIMAGE_AVIF OFF CACHE BOOL "" FORCE)
    set(SDLIMAGE_JXL OFF CACHE BOOL "" FORCE)
    set(SDLIMAGE_TIF OFF CACHE BOOL "" FORCE)
    set(SDLIMAGE_WEBP OFF CACHE BOOL "" FORCE)
    FetchContent_Declare(SDL3_image
        GIT_REPOSITORY https://github.com/libsdl-org/SDL_image.git
        GIT_TAG        ${SDL3_IMAGE_TAG}
        GIT_SHALLOW    TRUE
        GIT_PROGRESS   TRUE)
    FetchContent_MakeAvailable(SDL3_image)
    hen_external(sdl3_image
        INCLUDE_DIRS "${sdl3_image_SOURCE_DIR}/include"
        HEADERS      SDL3_image/SDL_image.h
        LIBS         SDL3_image::SDL3_image-static
        REQUIRES     sdl3)
endif()
