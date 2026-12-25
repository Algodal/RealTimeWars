# External C libraries. One file per library in this folder; declare a
# library after the ones it REQUIRES. To add one:
#   1. write external/<name>.cmake with a hen_external(<name> ...) call
#   2. include it below
#   3. add <name> to EXTERNALS in the top CMakeLists.txt

include(${CMAKE_CURRENT_LIST_DIR}/vulkan.cmake)   # no bindings of its own: read in SDL's run
include(${CMAKE_CURRENT_LIST_DIR}/sdl3.cmake)
include(${CMAKE_CURRENT_LIST_DIR}/sdl3_image.cmake)
