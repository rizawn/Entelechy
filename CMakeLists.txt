cmake_minimum_required(VERSION 3.25)
project(entelechy_native LANGUAGES C CXX)

# Entelechy native build : C17 mechanics core, unit tests, and the
# GDExtension bridge. Scope: core/, native/, tests/unit/. The Godot runtime tests are
# enabled only when GODOT_EXE points at a Godot 4.7.x console executable.

set(CMAKE_C_STANDARD 17)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")

set(GODOT_EXE "" CACHE FILEPATH "Godot 4.7.x console executable (enables godot_* tests)")

function(entelechy_strict tgt)
  if(MSVC)
    target_compile_options(${tgt} PRIVATE /W4 /WX)
  else()
    target_compile_options(${tgt} PRIVATE -Wall -Wextra -Wpedantic -Wconversion -Wshadow -Werror)
  endif()
endfunction()

# ---- C17 core: no Godot headers, no allocation ----
add_library(genesis_core STATIC core/src/mechanics.c core/src/network.c core/src/plant.c
  core/src/circuit.c core/src/emachine.c core/src/train.c core/src/fluid.c
  core/src/analog.c core/src/digital.c core/src/board.c core/src/computer.c core/src/route.c)
target_include_directories(genesis_core PUBLIC core/include)
if(NOT MSVC)
  target_link_libraries(genesis_core PUBLIC m)
endif()
entelechy_strict(genesis_core)

# ---- Unit tests ----
add_executable(test_mechanics tests/unit/test_mechanics.c)
target_link_libraries(test_mechanics PRIVATE genesis_core)
entelechy_strict(test_mechanics)
add_executable(test_network tests/unit/test_network.c)
target_link_libraries(test_network PRIVATE genesis_core)
entelechy_strict(test_network)
add_executable(test_plant tests/unit/test_plant.c)
target_link_libraries(test_plant PRIVATE genesis_core)
entelechy_strict(test_plant)
add_executable(test_circuit tests/unit/test_circuit.c)
target_link_libraries(test_circuit PRIVATE genesis_core)
entelechy_strict(test_circuit)
add_executable(test_train tests/unit/test_train.c)
target_link_libraries(test_train PRIVATE genesis_core)
entelechy_strict(test_train)
foreach(unit analog digital board computer route fluid)
  add_executable(test_${unit} tests/unit/test_${unit}.c)
  target_link_libraries(test_${unit} PRIVATE genesis_core)
  entelechy_strict(test_${unit})
endforeach()

# ---- GDExtension bridge (C++17 over the raw validated interface header) ----
add_library(mechanical_bridge SHARED native/src/mechanical_bridge.cpp native/src/electronics.cpp)
target_include_directories(mechanical_bridge PRIVATE native/third_party/gdextension)
target_link_libraries(mechanical_bridge PRIVATE genesis_core)
set_target_properties(mechanical_bridge PROPERTIES PREFIX ""
  LINK_DEPENDS "${CMAKE_SOURCE_DIR}/native/godot/scripts/probe.gd") # restage an edited probe
entelechy_strict(mechanical_bridge)

enable_testing()
foreach(cfg Debug Release)
  foreach(unit mechanics network plant circuit train analog digital board computer route fluid)
    add_test(NAME unit_${unit}_${cfg} COMMAND test_${unit} CONFIGURATIONS ${cfg})
    set_tests_properties(unit_${unit}_${cfg} PROPERTIES
      PASS_REGULAR_EXPRESSION "SUMMARY: [0-9]+ checks, 0 failed")
  endforeach()
endforeach()

if(GODOT_EXE)
  set(stage "${CMAKE_BINARY_DIR}/godot/$<CONFIG>")
  add_custom_command(TARGET mechanical_bridge POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E make_directory "${stage}/bin" "${stage}/scripts" "${stage}/.godot"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different "$<TARGET_FILE:mechanical_bridge>" "${stage}/bin/mechanical_bridge.dll"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/native/godot/project.godot" "${stage}/project.godot"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/native/godot/mechanical_bridge.gdextension" "${stage}/mechanical_bridge.gdextension"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different "${CMAKE_SOURCE_DIR}/native/godot/scripts/probe.gd" "${stage}/scripts/probe.gd"
    # Pre-seed the extension list: a clean first --import that late-loads a
    # class-registering DLL crashes Godot 4.7.2 (see docs/reports/KNOWN_ISSUES.md).
    COMMAND ${CMAKE_COMMAND} -E echo "res://mechanical_bridge.gdextension" > "${stage}/.godot/extension_list.cfg"
    VERBATIM)
  foreach(cfg Debug Release)
    set(dir "${CMAKE_BINARY_DIR}/godot/${cfg}")
    add_test(NAME godot_import_${cfg}
      COMMAND "${GODOT_EXE}" --headless --path "${dir}" --import CONFIGURATIONS ${cfg})
    add_test(NAME godot_runtime_${cfg}
      COMMAND "${GODOT_EXE}" --headless --path "${dir}" -s res://scripts/probe.gd CONFIGURATIONS ${cfg})
    set_tests_properties(godot_runtime_${cfg} PROPERTIES DEPENDS godot_import_${cfg}
      PASS_REGULAR_EXPRESSION "PROBE RESULT checks=[0-9]+ failures=0"
      FAIL_REGULAR_EXPRESSION "PROBE FAIL")
  endforeach()
endif()
