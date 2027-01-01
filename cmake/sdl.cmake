# Use the exact SDL headers and libraries shipped to consumers.
set(release SDL-3.4.20-r1)
set(hash_x86_64-windows-msvc 3298829089dd86ec1b2121de176de07ace29ba31ff0804ab63cfc8ec8b040753)
set(hash_aarch64-windows-msvc 77d4287eae322bb90d77dad470009cc1168a5f0c67d5a508e111f15a8fcb0331)
set(hash_x86_64-linux-gnu 302e0a046f24abc13f10e027560e1c97ded557ac7e3c4b88bfa3515586867045)
set(hash_aarch64-linux-gnu f7e0fb0f4de21df23ef7d112ac95048df43c9cf2bd49e6a592e08c0a22a27874)
set(hash_x86_64-macos 8808807634b102863d00abbae9707601647943b1b12caa0d491fd9bdb4417b2d)
set(hash_aarch64-macos b0d0524789c246fe31681a6e6790b7b0c45e46713320f998e3aa5b8b5007e7a1)
if(NOT DEFINED hash_${TARGET})
  message(FATAL_ERROR "Unknown or missing -DTARGET=${TARGET}")
endif()

if(WIN32)
  set(extension zip)
else()
  set(extension tar.gz)
endif()
set(asset "${release}-${TARGET}.${extension}")
include(FetchContent)
FetchContent_Declare(sdl
  URL "https://github.com/just-lsh/sdl3-prebuilt/releases/download/${release}/${asset}"
  URL_HASH "SHA256=${hash_${TARGET}}"
  TLS_VERIFY ON)
# FetchContent strips the archive's single top-level target directory.
FetchContent_MakeAvailable(sdl)
find_package(SDL3 CONFIG REQUIRED PATHS "${sdl_SOURCE_DIR}" NO_DEFAULT_PATH)
