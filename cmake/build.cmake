cmake_minimum_required(VERSION 3.24)
get_filename_component(root "${CMAKE_CURRENT_LIST_DIR}/.." ABSOLUTE)
set(build "${root}/build/${TARGET}")
set(stage "${root}/stage/${TARGET}/imgui")
set(options)
if("${TARGET}" MATCHES "-macos$")
  if("${TARGET}" MATCHES "^aarch64")
    set(arch arm64)
  else()
    set(arch x86_64)
  endif()
  list(APPEND options -DCMAKE_OSX_ARCHITECTURES=${arch} -DCMAKE_OSX_DEPLOYMENT_TARGET=11.0)
endif()

execute_process(COMMAND "${CMAKE_COMMAND}" -S "${root}" -B "${build}" -G Ninja
  "-DTARGET=${TARGET}" -DCMAKE_BUILD_TYPE=Release "-DCMAKE_INSTALL_PREFIX=${stage}"
  ${options} COMMAND_ERROR_IS_FATAL ANY)
execute_process(COMMAND "${CMAKE_COMMAND}" --build "${build}" COMMAND_ERROR_IS_FATAL ANY)
# The Windows ARM64 binaries are cross-compiled on an x64 machine.
if(NOT "${TARGET}" STREQUAL "aarch64-windows-msvc")
  execute_process(COMMAND "${CMAKE_CTEST_COMMAND}" --test-dir "${build}"
    --output-on-failure --no-tests=error COMMAND_ERROR_IS_FATAL ANY)
endif()
execute_process(COMMAND "${CMAKE_COMMAND}" --install "${build}" COMMAND_ERROR_IS_FATAL ANY)
