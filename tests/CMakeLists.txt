# Francois Keith, JRL, CNRS/AIST Creation: 19/08/2010 History:
#
# Copyright CNRS/AIST

set(SCH_SHARED_TESTS_SOURCE_DIR
    ""
    CACHE PATH "Location of the sch-shared-tests sources")

if(NOT EXISTS "${SCH_SHARED_TESTS_SOURCE_DIR}/examples/example1.cpp")
  foreach(prefix IN LISTS CMAKE_PREFIX_PATH)
    if(EXISTS "${prefix}/examples/example1.cpp")
      set(SCH_SHARED_TESTS_SOURCE_DIR
          "${prefix}"
          CACHE PATH "Location of the sch-shared-tests sources" FORCE)
      break()
    endif()
  endforeach()
endif()

if(NOT EXISTS "${SCH_SHARED_TESTS_SOURCE_DIR}/examples/example1.cpp")
  include(FetchContent)
  FetchContent_Declare(
    sch_shared_tests
    GIT_REPOSITORY https://github.com/jrl-umi3218/sch-shared-tests
    GIT_TAG ce43d38e592f15c1716a72e3492a15329045e9c)
  FetchContent_GetProperties(sch_shared_tests)
  if(NOT sch_shared_tests_POPULATED)
    FetchContent_Populate(sch_shared_tests)
  endif()
  set(SCH_SHARED_TESTS_SOURCE_DIR
      "${sch_shared_tests_SOURCE_DIR}"
      CACHE PATH "Location of the sch-shared-tests sources" FORCE)
endif()

if(NOT EXISTS "${SCH_SHARED_TESTS_SOURCE_DIR}/examples/example1.cpp")
  message(FATAL_ERROR "Unable to locate the sch-shared-tests sources")
endif()

# Keep the historical include path (shared-tests/...) for the test sources while
# allowing the sources to come from a Nix package or FetchContent.
set(SCH_SHARED_TESTS_INCLUDE_DIR "${CMAKE_CURRENT_BINARY_DIR}")
if(NOT EXISTS "${SCH_SHARED_TESTS_INCLUDE_DIR}/shared-tests")
  file(CREATE_LINK "${SCH_SHARED_TESTS_SOURCE_DIR}"
       "${SCH_SHARED_TESTS_INCLUDE_DIR}/shared-tests" SYMBOLIC)
endif()

# examples
function(add_example name)
  add_executable(${name} "${SCH_SHARED_TESTS_SOURCE_DIR}/examples/${name}.cpp"
                         example_test.cpp)
  target_include_directories(${name} PRIVATE "${SCH_SHARED_TESTS_INCLUDE_DIR}")
  target_link_libraries(${name} sch-core)
  add_test(NAME ${name} COMMAND $<TARGET_FILE:${name}>)
  if(${SCH_BUILD_BSD})
    target_compile_definitions(${name} PRIVATE "-DSCH_BUILD_BSD")
  endif()
endfunction()

if(NOT APPLE)
  add_example(example1)
endif()
add_example(example2)

# tests
macro(addUnitTest name)
  add_executable(
    ${name}
    ${name}.cpp "${SCH_SHARED_TESTS_SOURCE_DIR}/tests/common.cpp"
    "${SCH_SHARED_TESTS_SOURCE_DIR}/tests/common.h"
    "${SCH_SHARED_TESTS_SOURCE_DIR}/tests/includes.h")
  target_include_directories(${name} PRIVATE "${SCH_SHARED_TESTS_INCLUDE_DIR}")
  target_link_libraries(${name} sch-core)
  add_test(NAME ${name} COMMAND $<TARGET_FILE:${name}>)
endmacro(addUnitTest)

addunittest(test_animation)
addunittest(test_precision)
addunittest(test_general)
addunittest(test_random)
addunittest(test_stp_bv_performance)

# Data
set(DATA_FOLDER "${SCH_SHARED_TESTS_SOURCE_DIR}/data/")
add_custom_command(
  TARGET test_animation
  POST_BUILD
  COMMAND ${CMAKE_COMMAND} -E copy ${DATA_FOLDER}/sample_stpbv1.txt
          ${CMAKE_BINARY_DIR}/tests/
  COMMAND ${CMAKE_COMMAND} -E copy ${DATA_FOLDER}/sample_stpbv2.txt
          ${CMAKE_BINARY_DIR}/tests/
  COMMAND ${CMAKE_COMMAND} -E copy ${DATA_FOLDER}/sample_stp_p.txt
          ${CMAKE_BINARY_DIR}/tests/
  COMMAND ${CMAKE_COMMAND} -E copy ${DATA_FOLDER}/sample_polyhedron.otp
          ${CMAKE_BINARY_DIR}/tests/)
