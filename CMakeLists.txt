cmake_minimum_required(VERSION 3.27)
# No language here: henc builds the game. An external built from source
# (SDL3_LINKAGE=static) turns on C itself.
project(RTW VERSION 0.1.0 LANGUAGES NONE)

# --- Hen toolchain ------------------------------------------------------------
# HEN_ROOT: an unpacked Hen package (bin/henc.exe, bin/heni.exe, share/cmake/Hen).
set(HEN_ROOT "C:/Users/alric/projects/HEN/Compiler/dist/hen-0.4.0-windows-x64-release"
    CACHE PATH "Unpacked Hen package")
# a new HEN_ROOT: find henc and heni in it again
string(FIND "${HENC}" "${HEN_ROOT}/" _in_root)
if(HENC AND NOT _in_root EQUAL 0)
    unset(HENC CACHE)
    unset(HENI CACHE)
    unset(Hen_DIR CACHE)
endif()
find_package(Hen CONFIG REQUIRED PATHS "${HEN_ROOT}/share/cmake/Hen" NO_DEFAULT_PATH)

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
else()
    set(RTW_HEN_OPTIONS -g --define=EDITOR --define=DEBUG_TOOLS)    # the map editor and the debug tools are left out of release
endif()

file(GLOB_RECURSE RTW_SOURCES CONFIGURE_DEPENDS "${CMAKE_SOURCE_DIR}/src/*.hen")
list(REMOVE_ITEM RTW_SOURCES "${CMAKE_SOURCE_DIR}/src/main.hen")

hen_game(rtw
    SOURCES     src/main.hen ${RTW_SOURCES}    # the root first
    EXTERNALS   sdl3 sdl3_image
    MODULE_PATH src
    OPTIONS     ${RTW_HEN_OPTIONS})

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
