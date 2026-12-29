cmake_minimum_required(VERSION 3.27)
# No language here: henc builds the game. An external built from source
# (SDL3_LINKAGE=static) turns on C itself.
project(RTW VERSION 0.1.0 LANGUAGES NONE)

# --- Hen toolchain ------------------------------------------------------------
# HEN_ROOT: an unpacked Hen package (bin/henc.exe, bin/heni.exe, share/cmake/Hen).
# Say where it is with -DHEN_ROOT=<folder>, the environment variable HEN_ROOT, or
# set(HEN_ROOT "<folder>") in local.cmake, a file of your own that git ignores.
set(HEN_ROOT "$ENV{HEN_ROOT}" CACHE PATH "Unpacked Hen package")
include("${CMAKE_SOURCE_DIR}/local.cmake" OPTIONAL)
if(NOT EXISTS "${HEN_ROOT}/share/cmake/Hen")
    message(FATAL_ERROR "No Hen package at HEN_ROOT='${HEN_ROOT}': see README.md, Build")
endif()
# a new HEN_ROOT: find henc and heni in it again
string(FIND "${HENC}" "${HEN_ROOT}/" _in_root)
if(HENC AND NOT _in_root EQUAL 0)
    unset(HENC CACHE)
    unset(HENI CACHE)
    unset(Hen_DIR CACHE)
endif()
find_package(Hen CONFIG REQUIRED PATHS "${HEN_ROOT}/share/cmake/Hen" NO_DEFAULT_PATH NO_CMAKE_FIND_ROOT_PATH)

list(APPEND CMAKE_MODULE_PATH "${CMAKE_SOURCE_DIR}/cmake")
include(HenExternal)

# --- External C libraries (external/<name>.cmake) -----------------------------
include(external/CMakeLists.txt)

# --- The game -----------------------------------------------------------------
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Debug)
endif()
if(CMAKE_BUILD_TYPE STREQUAL "Release")
    set(RTW_HEN_OPTIONS -O2 --release)
    if(WIN32)
        list(APPEND RTW_HEN_OPTIONS "--linker=--subsystem windows")    # no console window
    endif()
else()
    set(RTW_HEN_OPTIONS -g --define=EDITOR --define=DEBUG_TOOLS)    # the map editor and the debug tools are left out of release
endif()

if(EMSCRIPTEN AND NOT CMAKE_BUILD_TYPE STREQUAL "Release")
    list(APPEND RTW_HEN_OPTIONS -O1)    # without it open_map has more locals than a browser takes
endif()
file(GLOB_RECURSE RTW_SOURCES CONFIGURE_DEPENDS "${CMAKE_SOURCE_DIR}/src/*.hen")
list(REMOVE_ITEM RTW_SOURCES "${CMAKE_SOURCE_DIR}/src/main.hen")

hen_game(rtw
    SOURCES     src/main.hen ${RTW_SOURCES}    # the root first
    EXTERNALS   sdl3
    MODULE_PATH src
    OPTIONS     ${RTW_HEN_OPTIONS})

# The game for a browser: presets web-debug and web-release. A page, web/shell.html, with the
# maps inside. The zip for itch: cmake --build --preset web-release --target package_game
if(EMSCRIPTEN)
    enable_language(C)
    file(GLOB RTW_MAPS CONFIGURE_DEPENDS "${CMAKE_SOURCE_DIR}/maps/*.txt")
    set(RTW_SHELL "${CMAKE_SOURCE_DIR}/web/shell.html")
    set_target_properties(rtw PROPERTIES OUTPUT_NAME index LINK_DEPENDS "${RTW_MAPS};${RTW_SHELL}")
    target_link_options(rtw PRIVATE
        "SHELL:--shell-file \"${RTW_SHELL}\""
        "SHELL:--preload-file \"${CMAKE_SOURCE_DIR}/maps@/maps\""
        -sALLOW_MEMORY_GROWTH=1 -sSTACK_SIZE=4MB -sENVIRONMENT=web
        "$<IF:$<CONFIG:Release>,-O2,-sASSERTIONS=2;-sSTACK_OVERFLOW_CHECK=2;-g>")
    add_custom_target(run
        COMMAND "${EMSCRIPTEN_ROOT_PATH}/emrun.exe" --no_emrun_detect index.html
        DEPENDS rtw
        WORKING_DIRECTORY "${CMAKE_BINARY_DIR}"
        USES_TERMINAL)
    set(RTW_PACKAGE "rtw-${PROJECT_VERSION}-web")
    set(RTW_PACKAGE_DIR "${CMAKE_BINARY_DIR}/${RTW_PACKAGE}")
    # itch wants index.html at the top of the zip
    add_custom_target(package_game
        COMMAND ${CMAKE_COMMAND} -E rm -rf "${RTW_PACKAGE_DIR}" "${RTW_PACKAGE_DIR}.zip"
        COMMAND ${CMAKE_COMMAND} -E make_directory "${RTW_PACKAGE_DIR}"
        COMMAND ${CMAKE_COMMAND} -E copy index.html index.js index.wasm index.data
                "${CMAKE_SOURCE_DIR}/LICENSE" "${CMAKE_SOURCE_DIR}/external/SDL3-LICENSE.txt" "${RTW_PACKAGE_DIR}"
        COMMAND ${CMAKE_COMMAND} -E chdir "${RTW_PACKAGE_DIR}" ${CMAKE_COMMAND} -E tar cf "${RTW_PACKAGE_DIR}.zip" --format=zip
                index.html index.js index.wasm index.data LICENSE SDL3-LICENSE.txt
        DEPENDS rtw
        WORKING_DIRECTORY "${CMAKE_BINARY_DIR}"
        VERBATIM)
    return()    # the rest is for desktop builds
endif()

# The maps go next to the game
file(GLOB RTW_MAPS CONFIGURE_DEPENDS "${CMAKE_SOURCE_DIR}/maps/*.txt")
set(RTW_MAP_COPIES)
foreach(map IN LISTS RTW_MAPS)
    get_filename_component(map_name "${map}" NAME)
    set(copy "${CMAKE_BINARY_DIR}/maps/${map_name}")
    add_custom_command(OUTPUT "${copy}"
        COMMAND ${CMAKE_COMMAND} -E make_directory "${CMAKE_BINARY_DIR}/maps"
        COMMAND ${CMAKE_COMMAND} -E copy_if_different "${map}" "${copy}"
        DEPENDS "${map}" VERBATIM)
    list(APPEND RTW_MAP_COPIES "${copy}")
endforeach()
add_custom_target(rtw_maps DEPENDS ${RTW_MAP_COPIES})
add_dependencies(rtw rtw_maps)

# --- Tests: each rules module's own # test blocks (ctest --preset debug) --------
enable_testing()
foreach(m rules map mapfile editor view path unit sight order round meet group guard patrol hunt aim fire chase cover retreat menu tools result commanders brain)
    # every test is one of its own here, so that they run side by side
    set(file "${CMAKE_SOURCE_DIR}/src/${m}.hen")
    set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${file}")
    file(STRINGS "${file}" lines REGEX "^# test \"")
    foreach(line IN LISTS lines)
        string(REGEX REPLACE "^# test \"([^\"]*)\".*" "\\1" test "${line}")
        add_test(NAME "${m}: ${test}" COMMAND "${HENC}" --test "--filter=${test}" "${file}")
    endforeach()
endforeach()

# plays the map in the source folder, so that F5 shows a change to it at once.
# Another one: cmake -DRTW_MAP=maps/<name>.txt --preset debug
set(RTW_MAP "maps/start.txt" CACHE STRING "The map that the target run plays")
add_custom_target(run
    COMMAND rtw.exe "${CMAKE_SOURCE_DIR}/${RTW_MAP}"
    DEPENDS rtw
    WORKING_DIRECTORY "${CMAKE_BINARY_DIR}"
    USES_TERMINAL)

# --- The package for players: cmake --build --preset release --target package_game ---
set(RTW_PACKAGE "rtw-${PROJECT_VERSION}-windows-x64")
set(RTW_PACKAGE_DIR "${CMAKE_BINARY_DIR}/${RTW_PACKAGE}")
set(RTW_PACKAGE_DLLS)
if(SDL3_LINKAGE STREQUAL "shared")
    set(RTW_PACKAGE_DLLS "${CMAKE_BINARY_DIR}/SDL3.dll")
endif()
add_custom_target(package_game
    COMMAND ${CMAKE_COMMAND} -E rm -rf "${RTW_PACKAGE_DIR}" "${RTW_PACKAGE_DIR}.zip"
    COMMAND ${CMAKE_COMMAND} -E make_directory "${RTW_PACKAGE_DIR}/maps"
    COMMAND ${CMAKE_COMMAND} -E copy "$<IF:$<BOOL:${WIN32}>,${CMAKE_BINARY_DIR}/rtw.exe,${CMAKE_BINARY_DIR}/rtw>"
            ${RTW_PACKAGE_DLLS} "${CMAKE_SOURCE_DIR}/LICENSE" "${CMAKE_SOURCE_DIR}/HOW_TO_PLAY.txt" "${RTW_PACKAGE_DIR}"
    COMMAND ${CMAKE_COMMAND} -E copy "${CMAKE_SOURCE_DIR}/external/SDL3-LICENSE.txt" "${RTW_PACKAGE_DIR}"
    COMMAND ${CMAKE_COMMAND} -E copy ${RTW_MAPS} "${RTW_PACKAGE_DIR}/maps"
    COMMAND ${CMAKE_COMMAND} -E chdir "${CMAKE_BINARY_DIR}" ${CMAKE_COMMAND} -E tar cf "${RTW_PACKAGE}.zip" --format=zip "${RTW_PACKAGE}"
    DEPENDS rtw rtw_maps
    VERBATIM)
