file(STRINGS "${CMAKE_CURRENT_LIST_DIR}/../imgui/source/imgui.h" line
  REGEX "^#define IMGUI_VERSION +\"")
if(NOT line MATCHES "^#define IMGUI_VERSION +\"([0-9.]+)\"")
  message(FATAL_ERROR "Cannot determine Dear ImGui version")
endif()
set(imgui_version "${CMAKE_MATCH_1}")
if(CMAKE_SCRIPT_MODE_FILE)
  execute_process(COMMAND "${CMAKE_COMMAND}" -E echo "${imgui_version}")
endif()
