# SDL3.
#   SDL3_LINKAGE=shared  the install at SDL3_ROOT; SDL3.dll is copied beside the game
#   SDL3_LINKAGE=static  SDL3 built from source into libSDL3.a (needs a C compiler):
#                        downloads SDL3_TAG, or uses -DFETCHCONTENT_SOURCE_DIR_SDL3=<checkout>
set(SDL3_LINKAGE "shared" CACHE STRING "Link SDL3 as shared (DLL) or static (built from source)")
set_property(CACHE SDL3_LINKAGE PROPERTY STRINGS shared static)
set(SDL3_ROOT "C:/Program Files (x86)/SDL3" CACHE PATH "SDL3 install prefix (include/ lib/ bin/), shared mode")
set(SDL3_TAG "release-3.4.22" CACHE STRING "SDL3 git tag built in static mode")

if(SDL3_LINKAGE STREQUAL "shared")
    hen_external(sdl3
        ROOT    "${SDL3_ROOT}"
        HEADERS SDL3/SDL.h
        LIBS    lib/libSDL3.dll.a
        DLLS    bin/SDL3.dll)
elseif(SDL3_LINKAGE STREQUAL "static")
    enable_language(C)
    include(FetchContent)
    set(SDL_SHARED OFF CACHE BOOL "" FORCE)
    set(SDL_STATIC ON CACHE BOOL "" FORCE)
    set(SDL_TEST_LIBRARY OFF CACHE BOOL "" FORCE)
    set(SDL_TESTS OFF CACHE BOOL "" FORCE)
    set(SDL_EXAMPLES OFF CACHE BOOL "" FORCE)
    set(SDL_INSTALL OFF CACHE BOOL "" FORCE)
    FetchContent_Declare(SDL3
        GIT_REPOSITORY https://github.com/libsdl-org/SDL.git
        GIT_TAG        ${SDL3_TAG}
        GIT_SHALLOW    TRUE
        GIT_PROGRESS   TRUE)
    FetchContent_MakeAvailable(SDL3)
    # what a static SDL3 uses from Windows
    set(SDL3_SYSTEM_LIBS)
    if(WIN32)
        set(SDL3_SYSTEM_LIBS kernel32 user32 gdi32 winmm imm32 ole32 oleaut32 version
                             uuid advapi32 setupapi shell32 hid cfgmgr32 dinput8)
    endif()
    hen_external(sdl3
        INCLUDE_DIRS "${sdl3_SOURCE_DIR}/include"
        HEADERS      SDL3/SDL.h
        LIBS         SDL3::SDL3-static
        SYSTEM_LIBS  ${SDL3_SYSTEM_LIBS})
else()
    message(FATAL_ERROR "SDL3_LINKAGE must be shared or static, not '${SDL3_LINKAGE}'")
endif()
