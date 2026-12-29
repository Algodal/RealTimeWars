# ============================================================================
# HenExternal.cmake -- external C libraries for a Hen game.
#
# An external is a prebuilt C library (headers + import library + DLL). For
# each one, heni turns its headers into Hen modules in HEN_BINDINGS_DIR, and
# hen_game() links its import library and copies its DLLs beside the game.
#
#   hen_external(sdl3
#       ROOT     "C:/Program Files (x86)/SDL3"   # prefix with include/ lib/ bin/ (optional)
#       INCLUDE_DIRS <dirs>                       # header folders (default ROOT/include)
#       HEADERS  SDL3/SDL.h                       # entry headers, under INCLUDE_DIRS
#       LIBS     lib/libSDL3.dll.a                # import/static libs (under ROOT) or CMake targets
#       SYSTEM_LIBS winmm imm32                   # lib<name>.a from HEN_C_TOOLCHAIN/lib
#       DLLS     bin/SDL3.dll                     # copied beside the game
#       REQUIRES <other externals>                # their headers, libs and DLLs too
#       HENI_ARGS <extra heni arguments>)
#
#   hen_game(rtw SOURCES src/main.hen EXTERNALS sdl3 [hen_executable args...])
#
# All externals share one bindings folder: a library built on SDL3 (such as
# SDL3_image) imports SDL3's modules, and two copies of them would be two
# different SDL_Renderer types to Hen.
# ============================================================================

include_guard(GLOBAL)

set(HEN_BINDINGS_DIR "${CMAKE_BINARY_DIR}/bindings" CACHE PATH
    "Folder for the Hen modules heni generates from external C headers")

# The C system headers heni (libclang) needs: stdbool.h, stdint.h, ...
# Taken from an MSYS2 UCRT64 (or other MinGW) toolchain.
set(HEN_C_TOOLCHAIN "C:/msys64/ucrt64" CACHE PATH
    "MinGW toolchain whose include/ and lib/clang/*/include heni searches")
if(EMSCRIPTEN)
    # a build for the web: Emscripten's own headers, and types as big as they are there
    set(HEN_WEB_TARGET "wasm32-unknown-emscripten")
    file(GLOB _clang_inc LIST_DIRECTORIES true "${EMSCRIPTEN_ROOT_PATH}/../lib/clang/*/include")
    list(GET _clang_inc 0 _clang_inc)
    set(HEN_C_INCLUDE_DIRS "${EMSCRIPTEN_SYSROOT}/include;${_clang_inc}")
endif()
if(NOT HEN_C_INCLUDE_DIRS)
    set(_inc "${HEN_C_TOOLCHAIN}/include")
    file(GLOB _clang_inc LIST_DIRECTORIES true "${HEN_C_TOOLCHAIN}/lib/clang/*/include")
    list(SORT _clang_inc COMPARE NATURAL ORDER DESCENDING)
    list(GET _clang_inc 0 _clang_inc)
    if(NOT EXISTS "${_inc}/stdio.h" OR NOT EXISTS "${_clang_inc}/stdbool.h")
        message(FATAL_ERROR "No C system headers under HEN_C_TOOLCHAIN=${HEN_C_TOOLCHAIN}. "
                            "Set HEN_C_TOOLCHAIN, or HEN_C_INCLUDE_DIRS directly.")
    endif()
    set(HEN_C_INCLUDE_DIRS "${_inc};${_clang_inc}" CACHE STRING
        "C system header folders passed to heni (semicolon-separated)")
endif()

if(NOT HENI)
    get_filename_component(_henc_dir "${HENC}" DIRECTORY)
    find_program(HENI NAMES heni heni.exe HINTS "${_henc_dir}" "${HEN_ROOT}/bin"
                 DOC "Path to heni")
endif()
if(NOT HENI)
    message(FATAL_ERROR "heni was not found. Set -DHENI=<path to heni>.")
endif()

function(hen_external name)
    cmake_parse_arguments(E "" "ROOT" "HEADERS;LIBS;SYSTEM_LIBS;DLLS;REQUIRES;HENI_ARGS;INCLUDE_DIRS" ${ARGN})
    if(E_ROOT AND NOT EXISTS "${E_ROOT}")
        message(FATAL_ERROR "hen_external(${name}): ROOT '${E_ROOT}' does not exist")
    endif()
    if(NOT E_HEADERS)
        message(FATAL_ERROR "hen_external(${name}): HEADERS is required")
    endif()

    macro(_abs out base)
        set(${out})
        foreach(f ${ARGN})
            if(IS_ABSOLUTE "${f}" OR TARGET "${f}")
                list(APPEND ${out} "${f}")
            else()
                list(APPEND ${out} "${base}/${f}")
            endif()
        endforeach()
    endmacro()

    _abs(incs "${E_ROOT}" ${E_INCLUDE_DIRS})
    if(NOT incs)
        set(incs "${E_ROOT}/include")
    endif()
    _abs(headers "${incs}" ${E_HEADERS})
    _abs(libs "${E_ROOT}" ${E_LIBS})
    _abs(dlls "${E_ROOT}" ${E_DLLS})
    foreach(lib ${E_SYSTEM_LIBS})
        find_library(HEN_SYSLIB_${lib} NAMES ${lib}
                     PATHS "${HEN_C_TOOLCHAIN}/lib" NO_DEFAULT_PATH NO_CACHE)
        if(NOT HEN_SYSLIB_${lib})
            message(FATAL_ERROR "hen_external(${name}): lib${lib}.a not in ${HEN_C_TOOLCHAIN}/lib")
        endif()
        list(APPEND libs "${HEN_SYSLIB_${lib}}")
    endforeach()
    foreach(f ${headers} ${libs} ${dlls})
        if(NOT TARGET "${f}" AND NOT EXISTS "${f}")
            message(FATAL_ERROR "hen_external(${name}): '${f}' does not exist")
        endif()
    endforeach()

    # what this library's headers include from the libraries it builds on
    set(all_incs ${incs})
    set(dep_stamps)
    foreach(req ${E_REQUIRES})
        if(NOT TARGET hen_ext_${req})
            message(FATAL_ERROR "hen_external(${name}): REQUIRES ${req}, which is not declared "
                                "yet (declare it first in external/CMakeLists.txt)")
        endif()
        get_property(req_incs GLOBAL PROPERTY HEN_EXT_${req}_INCLUDE_DIRS)
        get_property(req_stamp GLOBAL PROPERTY HEN_EXT_${req}_STAMP)
        list(APPEND all_incs ${req_incs})
        list(APPEND dep_stamps "${req_stamp}")
    endforeach()
    list(REMOVE_DUPLICATES all_incs)

    set(heni_args --per-header "--output=${HEN_BINDINGS_DIR}")
    foreach(d ${HEN_C_INCLUDE_DIRS} ${all_incs})
        list(APPEND heni_args "--include-dir=${d}")
    endforeach()
    if(EMSCRIPTEN)
        list(APPEND heni_args "--target=${HEN_WEB_TARGET}")
    endif()
    list(APPEND heni_args ${E_HENI_ARGS})

    # regenerate when any header of the library changes
    set(header_deps)
    foreach(d ${incs})
        file(GLOB_RECURSE h CONFIGURE_DEPENDS "${d}/*.h")
        list(APPEND header_deps ${h})
    endforeach()

    set(stamp "${CMAKE_BINARY_DIR}/hen_external/${name}.stamp")
    add_custom_command(
        OUTPUT "${stamp}"
        COMMAND ${CMAKE_COMMAND} -E make_directory "${HEN_BINDINGS_DIR}"
        COMMAND "${HENI}" ${heni_args} ${headers}
        COMMAND ${CMAKE_COMMAND} -E touch "${stamp}"
        DEPENDS ${header_deps} ${dep_stamps} "${HENI}"
        COMMENT "heni: Hen bindings for ${name}"
        VERBATIM)
    add_custom_target(hen_ext_${name} DEPENDS "${stamp}")
    foreach(req ${E_REQUIRES})
        add_dependencies(hen_ext_${name} hen_ext_${req})
    endforeach()

    set_property(GLOBAL PROPERTY HEN_EXT_${name}_INCLUDE_DIRS ${all_incs})
    set_property(GLOBAL PROPERTY HEN_EXT_${name}_STAMP "${stamp}")
    set_property(GLOBAL PROPERTY HEN_EXT_${name}_LIBS ${libs})
    set_property(GLOBAL PROPERTY HEN_EXT_${name}_DLLS ${dlls})
    set_property(GLOBAL PROPERTY HEN_EXT_${name}_REQUIRES ${E_REQUIRES})
    set_property(GLOBAL APPEND PROPERTY HEN_EXTERNALS ${name})
endfunction()

# the externals named and every one they require, dependencies after users
function(_hen_external_closure out)
    set(result)
    set(todo ${ARGN})
    while(todo)
        list(POP_FRONT todo n)
        if(NOT TARGET hen_ext_${n})
            message(FATAL_ERROR "unknown external '${n}' (see external/CMakeLists.txt)")
        endif()
        if(NOT n IN_LIST result)
            list(APPEND result ${n})
            get_property(reqs GLOBAL PROPERTY HEN_EXT_${n}_REQUIRES)
            list(APPEND todo ${reqs})
        endif()
    endwhile()
    set(${out} ${result} PARENT_SCOPE)
endfunction()

function(hen_game name)
    cmake_parse_arguments(G "" "" "EXTERNALS;LINK;MODULE_PATH;DEPENDS;SOURCES;DEFINES;OPTIONS" ${ARGN})
    _hen_external_closure(exts ${G_EXTERNALS})

    set(link ${G_LINK})
    set(deps ${G_DEPENDS})
    set(dll_outs)
    foreach(e ${exts})
        get_property(libs GLOBAL PROPERTY HEN_EXT_${e}_LIBS)
        get_property(dlls GLOBAL PROPERTY HEN_EXT_${e}_DLLS)
        get_property(stamp GLOBAL PROPERTY HEN_EXT_${e}_STAMP)
        list(APPEND link ${libs})
        list(APPEND deps hen_ext_${e} "${stamp}")
        foreach(dll ${dlls})
            get_filename_component(dll_name "${dll}" NAME)
            set(dll_out "${CMAKE_CURRENT_BINARY_DIR}/${dll_name}")
            add_custom_command(
                OUTPUT "${dll_out}"
                COMMAND ${CMAKE_COMMAND} -E copy_if_different "${dll}" "${dll_out}"
                DEPENDS "${dll}"
                COMMENT "Copying ${dll_name}"
                VERBATIM)
            list(APPEND dll_outs "${dll_out}")
        endforeach()
    endforeach()

    set(mp ${G_MODULE_PATH})
    if(exts)
        list(APPEND mp "${HEN_BINDINGS_DIR}")
    endif()

    if(EMSCRIPTEN)
        # henc makes the object, Emscripten links it: ${name}.html, .js and .wasm
        hen_object(${name}_object
            SOURCES ${G_SOURCES}
            TARGET ${HEN_WEB_TARGET}
            DEFINES ${G_DEFINES}
            OPTIONS ${G_OPTIONS}
            MODULE_PATH ${mp}
            DEPENDS ${deps})
        get_target_property(object ${name}_object HEN_OUTPUT_FILE)
        set_source_files_properties("${object}" PROPERTIES EXTERNAL_OBJECT TRUE GENERATED TRUE)
        add_executable(${name} "${object}")
        add_dependencies(${name} ${name}_object)
        set_target_properties(${name} PROPERTIES LINKER_LANGUAGE C SUFFIX ".html")
        target_link_libraries(${name} PRIVATE ${link})
        return()
    endif()

    hen_executable(${name} ${G_UNPARSED_ARGUMENTS}
        SOURCES ${G_SOURCES}
        DEFINES ${G_DEFINES}
        OPTIONS ${G_OPTIONS}
        MODULE_PATH ${mp}
        LINK ${link}
        DEPENDS ${deps})
    if(dll_outs)
        add_custom_target(${name}_dlls DEPENDS ${dll_outs})
        add_dependencies(${name} ${name}_dlls)
    endif()
endfunction()
