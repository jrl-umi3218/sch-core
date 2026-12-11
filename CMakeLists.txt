cmake_minimum_required(VERSION 3.22)
if(NOT DEFINED CMAKE_CXX_STANDARD)
  set(CMAKE_CXX_STANDARD 11)
endif()
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(CXX_DISABLE_WERROR True)
project(
  sch-core
  VERSION 1.4.5
  DESCRIPTION "Implementation of the Sphere-Torus Patches Bounding Volumes"
  HOMEPAGE_URL "http://idh.lirmm.fr/projects/stpbv"
  LANGUAGES CXX)

include(cmake/get-jrl-cmakemodules.cmake)
jrl_configure_defaults()

set(PROJECT_INCLUDE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/include")

# We add a recent version of FindBoost.cmake in our path
list(APPEND CMAKE_MODULE_PATH ${PROJECT_SOURCE_DIR}/CMakeModules)

# Search for dependencies. Boost
jrl_find_package(
  Boost
  REQUIRED
  COMPONENTS
  serialization
  EXPECTED_TARGETS
  Boost::serialization
  Boost::disable_autolinking)

jrl_option(BUILD_TESTING "Build unit tests." ON)
jrl_option(SCH_BUILD_BSD "Build without GPL components." OFF)
jrl_option(ENABLE_SIGFPE "Enable floating-point exceptions" OFF)
if(ENABLE_SIGFPE)
  if(NOT WIN32)
    add_definitions(-DENABLE_SIGFPE)
  endif()
endif()

# For MSVC, set local environment variable to enable finding the built dll of
# the main library when launching ctest with RUN_TESTS
if(MSVC)
  set(CMAKE_MSVCIDE_RUN_PATH "\$(SolutionDir)/src/\$(Configuration)")
endif(MSVC)

add_subdirectory(src)
add_subdirectory(examples)
if(BUILD_TESTING)
  enable_testing()
  add_subdirectory(tests)
endif()

jrl_export_package()
jrl_print_options_summary()
