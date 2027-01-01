cmake_minimum_required(VERSION 3.24)
project(imgui-prebuilt LANGUAGES CXX)
set(CMAKE_MSVC_RUNTIME_LIBRARY MultiThreaded)
include(cmake/sdl.cmake)

set(src "${CMAKE_CURRENT_SOURCE_DIR}/imgui/source")
set(sources
  ${src}/imgui.cpp
  ${src}/imgui_draw.cpp
  ${src}/imgui_tables.cpp
  ${src}/imgui_widgets.cpp
  ${src}/imgui_demo.cpp
  ${src}/backends/imgui_impl_sdl3.cpp
  ${src}/backends/imgui_impl_sdlgpu3.cpp)

add_library(imgui SHARED ${sources})
add_library(imgui-static STATIC ${sources})
foreach(lib imgui imgui-static)
  target_compile_features(${lib} PUBLIC cxx_std_11)
  target_include_directories(${lib} PUBLIC "${src}")
  set_target_properties(${lib} PROPERTIES POSITION_INDEPENDENT_CODE ON)
endforeach()
target_link_libraries(imgui PUBLIC SDL3::SDL3-shared)
target_link_libraries(imgui-static PUBLIC SDL3::SDL3-static)
if(WIN32)
  # IMGUI_IMPL_API inherits IMGUI_API, including for the SDL backends.
  target_compile_definitions(imgui PRIVATE "IMGUI_API=__declspec(dllexport)"
                                  INTERFACE "IMGUI_API=__declspec(dllimport)")
elseif(APPLE)
  target_link_libraries(imgui-static PUBLIC objc)
  set_target_properties(imgui PROPERTIES INSTALL_RPATH "@loader_path")
else()
  set_target_properties(imgui PROPERTIES INSTALL_RPATH "$ORIGIN")
  target_link_options(imgui PRIVATE "LINKER:-z,defs")
endif()

install(TARGETS imgui imgui-static RUNTIME DESTINATION bin
  LIBRARY DESTINATION lib ARCHIVE DESTINATION lib)
install(FILES ${src}/imgui.h ${src}/imconfig.h ${src}/imgui_internal.h
  ${src}/imstb_rectpack.h ${src}/imstb_textedit.h ${src}/imstb_truetype.h
  DESTINATION include)
install(FILES ${src}/backends/imgui_impl_sdl3.h ${src}/backends/imgui_impl_sdlgpu3.h
  DESTINATION include/backends)
install(FILES ${src}/LICENSE.txt imgui/THIRD-PARTY.txt DESTINATION licenses/imgui)
install(FILES ${sdl_SOURCE_DIR}/licenses/SDL3/LICENSE.txt DESTINATION licenses/SDL3)

include(cmake/version.cmake)
execute_process(COMMAND git -C "${src}" rev-parse HEAD OUTPUT_VARIABLE commit
  OUTPUT_STRIP_TRAILING_WHITESPACE COMMAND_ERROR_IS_FATAL ANY)
file(STRINGS "${sdl_SOURCE_DIR}/manifest/SDL.txt" sdl_info REGEX "^(version|commit)=")
set(manifest "version=${imgui_version}\ncommit=${commit}\n")
foreach(line IN LISTS sdl_info)
  string(APPEND manifest "sdl-${line}\n")
endforeach()
file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/imgui.txt" "${manifest}")
install(FILES "${CMAKE_CURRENT_BINARY_DIR}/imgui.txt" DESTINATION manifest)

enable_testing()
foreach(lib imgui imgui-static)
  add_executable(test-${lib} smoke.cpp)
  target_link_libraries(test-${lib} PRIVATE ${lib})
  add_test(NAME ${lib} COMMAND test-${lib})
endforeach()
if(WIN32)
  set_tests_properties(imgui PROPERTIES ENVIRONMENT_MODIFICATION
    "PATH=path_list_prepend:$<TARGET_FILE_DIR:SDL3::SDL3-shared>")
endif()
if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
  # The SDL 3.4.20 static archive contains non-PIC objects.
  target_link_options(test-imgui-static PRIVATE -no-pie)
endif()
