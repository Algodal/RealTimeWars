# Vulkan: headers and the loader's import library from the Vulkan SDK.
# heni reads vulkan/vulkan.h in SDL's run (external/sdl3.cmake), before
# SDL3/SDL_vulkan.h, so SDL's Vulkan functions use Vulkan's own types.
if(DEFINED ENV{VULKAN_SDK})
    set(_vk "$ENV{VULKAN_SDK}")
else()
    set(_vk "C:/VulkanSDK/1.3.211.0")
endif()
file(TO_CMAKE_PATH "${_vk}" _vk)
set(VULKAN_SDK "${_vk}" CACHE PATH "Vulkan SDK (Include/ Lib/)")
if(NOT EXISTS "${VULKAN_SDK}/Include/vulkan/vulkan.h")
    message(FATAL_ERROR "Vulkan SDK not found at '${VULKAN_SDK}': set VULKAN_SDK")
endif()
set(VULKAN_INCLUDE_DIR "${VULKAN_SDK}/Include")
set(VULKAN_LIBRARY "${VULKAN_SDK}/Lib/vulkan-1.lib")
