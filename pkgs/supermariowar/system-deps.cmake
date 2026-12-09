# Replacement for upstream cmake/BundledDeps.cmake: use system libraries
# instead of downloading them with FetchContent (no network in the sandbox).
find_package(PkgConfig REQUIRED)

find_package(SDL2 REQUIRED)
find_package(yaml-cpp REQUIRED)
find_package(ZLIB REQUIRED)

pkg_check_modules(SDL2_image REQUIRED IMPORTED_TARGET GLOBAL SDL2_image)
add_library(SDL2_image::SDL2_image ALIAS PkgConfig::SDL2_image)

pkg_check_modules(SDL2_mixer REQUIRED IMPORTED_TARGET GLOBAL SDL2_mixer)
add_library(SDL2_mixer::SDL2_mixer ALIAS PkgConfig::SDL2_mixer)

if(NOT NO_NETWORK)
    pkg_check_modules(ENET REQUIRED IMPORTED_TARGET GLOBAL libenet)
    add_library(enet ALIAS PkgConfig::ENET)
endif()

add_library(smw_zlib INTERFACE)
target_link_libraries(smw_zlib INTERFACE ZLIB::ZLIB)
