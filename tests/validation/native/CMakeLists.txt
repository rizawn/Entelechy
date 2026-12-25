cmake_minimum_required(VERSION 3.25)
project(entelechy_native_validation C CXX)

set(CMAKE_C_STANDARD 17)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")

set(LOGIC_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../logic")
set(GODOT_EXE "" CACHE FILEPATH "Godot 4.7.2 console executable for runtime tests")

function(val_strict tgt)
  if(MSVC)
    target_compile_options(${tgt} PRIVATE /W4 /WX /wd4127) # the self check compares two constants on purpose; MSVC 19.29 warns
  else()
    target_compile_options(${tgt} PRIVATE -Wall -Wextra -Wpedantic -Wconversion -Wshadow -Werror)
  endif()
endfunction()

# Pure C17 core: no Godot headers.
add_library(genesis_logic STATIC "${LOGIC_DIR}/logic.c")
target_include_directories(genesis_logic PUBLIC "${LOGIC_DIR}")
val_strict(genesis_logic)

add_executable(test_logic "${LOGIC_DIR}/test_logic.c")
target_link_libraries(test_logic PRIVATE genesis_logic)
val_strict(test_logic)

# GDExtension bridge (C++ calls C17 core).
add_library(val_bridge SHARED bridge/val_bridge.cpp)
target_include_directories(val_bridge PRIVATE third_party/gdextension)
target_link_libraries(val_bridge PRIVATE genesis_logic)
set_target_properties(val_bridge PROPERTIES PREFIX "")
val_strict(val_bridge)

enable_testing()
foreach(cfg Debug Release)
  add_test(NAME logic_truth_table_${cfg} COMMAND test_logic CONFIGURATIONS ${cfg})
  if(GODOT_EXE)
    set(stage "${CMAKE_BINARY_DIR}/godot/${cfg}")
    add_custom_command(TARGET val_bridge POST_BUILD
      COMMAND ${CMAKE_COMMAND} -E make_directory "${stage}/bin" "${stage}/scripts"
      COMMAND ${CMAKE_COMMAND} -E copy_if_different "$<TARGET_FILE:val_bridge>" "${stage}/bin/val_bridge.dll"
      COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_CURRENT_SOURCE_DIR}/godot_project/project.godot" "${stage}/project.godot"
      COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_CURRENT_SOURCE_DIR}/godot_project/val_bridge.gdextension" "${stage}/val_bridge.gdextension"
      COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_CURRENT_SOURCE_DIR}/godot_project/scripts/probe.gd" "${stage}/scripts/probe.gd"
      # Pre-seed the extension list: a clean first --import that late-loads the DLL crashes Godot 4.7.2 on exit.
      COMMAND ${CMAKE_COMMAND} -E make_directory "${stage}/.godot"
      COMMAND ${CMAKE_COMMAND} -E echo "res://val_bridge.gdextension" > "${stage}/.godot/extension_list.cfg"
      VERBATIM)
    add_test(NAME godot_import_${cfg}
      COMMAND "${GODOT_EXE}" --headless --path "${stage}" --import CONFIGURATIONS ${cfg})
    add_test(NAME godot_runtime_${cfg}
      COMMAND "${GODOT_EXE}" --headless --path "${stage}" -s res://scripts/probe.gd CONFIGURATIONS ${cfg})
    set_tests_properties(godot_runtime_${cfg} PROPERTIES DEPENDS godot_import_${cfg}
      PASS_REGULAR_EXPRESSION "PROBE RESULT checks=[0-9]+ failures=0" FAIL_REGULAR_EXPRESSION "PROBE FAIL")
  endif()
endforeach()
