# ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
# CMake file for the sch project: src subdirectory
#
# ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

# --- sources ---
include(${PROJECT_INCLUDE_DIR}/sch/SourcesLib.cmake)

# --- def, cflags and link flags ---

set(SOURCES "")
macro(AddSourceGroup files sub_folder)
  source_group("${sub_folder}" FILES ${${files}})
  list(APPEND SOURCES ${${files}})
endmacro(AddSourceGroup)

set(SOURCES_CD CD/CD_Pair.cpp CD/CD_Scene.cpp CD/CD_Simplex.cpp
               CD/CD_SimplexEnhanced.cpp)
addsourcegroup(SOURCES_CD "CD")

set(SOURCES_CD_Penetration CD_Penetration/CD_Depth.cpp)
if(NOT ${SCH_BUILD_BSD})
  list(APPEND SOURCES_CD_Penetration CD_Penetration/DT_TriEdge.h)
  list(APPEND SOURCES_CD_Penetration CD_Penetration/DT_TriEdge.cpp)
endif()
addsourcegroup(SOURCES_CD_Penetration "CD_Penetration")

set(SOURCES_File_Parsing File_Parsing/SimplestParsing.cpp)
addsourcegroup(SOURCES_File_Parsing "File_Parsing")

set(SOURCES_S_Object
    S_Object/S_Sphere.cpp
    S_Object/S_ObjectNormalized.cpp
    S_Object/S_Object.cpp
    S_Object/S_ObjectNonNormalized.cpp
    S_Object/S_Box.cpp
    S_Object/S_Superellipsoid.cpp
    S_Object/S_Point.cpp
    S_Object/S_Capsule.cpp
    S_Object/S_Cone.cpp
    S_Object/S_Cylinder.cpp)
addsourcegroup(SOURCES_S_Object "S_Object")

set(SOURCES_S_Polyhedron
    S_Polyhedron/S_PolyhedronVertex.cpp S_Polyhedron/Polyhedron_algorithms.cpp
    S_Polyhedron/S_Polyhedron.cpp)
addsourcegroup(SOURCES_S_Polyhedron "S_Polyhedron")

set(SOURCES_STP_BV
    STP-BV/STP_SmallSphere.cpp STP-BV/STP_Feature.cpp STP-BV/STP_BV.cpp
    STP-BV/STP_BV_P.cpp STP-BV/STP_BigSphere.cpp STP-BV/STP_Torus.cpp)
addsourcegroup(SOURCES_STP_BV "STP-BV")

add_library(sch-core SHARED ${SOURCES} ${HEADERS})
target_compile_features(sch-core PUBLIC cxx_std_11)
jrl_target_generate_deprecated_header(sch-core PUBLIC LIBRARY_NAME sch/core
                                      FILENAME sch/core/deprecated.hh)
target_include_directories(
  sch-core PUBLIC $<BUILD_INTERFACE:${PROJECT_INCLUDE_DIR}>
                  $<INSTALL_INTERFACE:include>)
target_link_libraries(sch-core PUBLIC Boost::serialization
                                      Boost::disable_autolinking)
if(${SCH_BUILD_BSD})
  target_compile_definitions(sch-core PRIVATE "-DSCH_BUILD_BSD")
endif()

set_target_properties(
  sch-core
  PROPERTIES SOVERSION ${PROJECT_VERSION_MAJOR}
             VERSION ${PROJECT_VERSION}
             COMPILE_OPTIONS "-Dsch_EXPORTS")

# Targets: * <prefix>/lib/libbar.a * <prefix>/lib/libbaz.a * header location
# after install: <prefix>/include/foo/Bar.hpp * headers can be included by C++
# code `#include <foo/Bar.hpp>`
jrl_target_headers(
  sch-core
  PUBLIC
  HEADERS
  ${PROJECT_SOURCE_DIR}/include/sch/sch_api.h
  ${PROJECT_SOURCE_DIR}/include/sch/CD/CD_Pair.h
  ${PROJECT_SOURCE_DIR}/include/sch/CD/CD_Scene.h
  ${PROJECT_SOURCE_DIR}/include/sch/CD/CD_SimplexEnhanced.h
  ${PROJECT_SOURCE_DIR}/include/sch/CD/CD_Simplex.h
  ${PROJECT_SOURCE_DIR}/include/sch/CD/GJK.h
  ${PROJECT_SOURCE_DIR}/include/sch/CD/CD_SimplexEnhanced.hxx
  ${PROJECT_SOURCE_DIR}/include/sch/CD/CD_Simplex.hxx
  ${PROJECT_SOURCE_DIR}/include/sch/CD_Penetration/CD_Depth.h
  ${PROJECT_SOURCE_DIR}/include/sch/File_Parsing/SimplestParsing.h
  ${PROJECT_SOURCE_DIR}/include/sch/Matrix/QuaternionT.h
  ${PROJECT_SOURCE_DIR}/include/sch/Matrix/SCH_Types.h
  ${PROJECT_SOURCE_DIR}/include/sch/Matrix/SmallMatrix3x3T.h
  ${PROJECT_SOURCE_DIR}/include/sch/Matrix/SmallMatrix4x4T.h
  ${PROJECT_SOURCE_DIR}/include/sch/Matrix/SmallVector3T.h
  ${PROJECT_SOURCE_DIR}/include/sch/Matrix/SmallVector4T.h
  ${PROJECT_SOURCE_DIR}/include/sch/S_Object/S_Box.h
  ${PROJECT_SOURCE_DIR}/include/sch/S_Object/S_Object.h
  ${PROJECT_SOURCE_DIR}/include/sch/S_Object/S_ObjectNonNormalized.h
  ${PROJECT_SOURCE_DIR}/include/sch/S_Object/S_ObjectNormalized.h
  ${PROJECT_SOURCE_DIR}/include/sch/S_Object/S_Sphere.h
  ${PROJECT_SOURCE_DIR}/include/sch/S_Object/S_Superellipsoid.h
  ${PROJECT_SOURCE_DIR}/include/sch/S_Object/S_Object.hxx
  ${PROJECT_SOURCE_DIR}/include/sch/S_Object/S_ObjectNonNormalized.hxx
  ${PROJECT_SOURCE_DIR}/include/sch/S_Object/S_ObjectNormalized.hxx
  ${PROJECT_SOURCE_DIR}/include/sch/S_Object/S_Point.h
  ${PROJECT_SOURCE_DIR}/include/sch/S_Object/S_Capsule.h
  ${PROJECT_SOURCE_DIR}/include/sch/S_Object/S_Cone.h
  ${PROJECT_SOURCE_DIR}/include/sch/S_Object/S_Cylinder.h
  ${PROJECT_SOURCE_DIR}/include/sch/S_Polyhedron/Polyhedron_algorithms.h
  ${PROJECT_SOURCE_DIR}/include/sch/S_Polyhedron/S_Polyhedron.h
  ${PROJECT_SOURCE_DIR}/include/sch/S_Polyhedron/S_PolyhedronVertex.h
  ${PROJECT_SOURCE_DIR}/include/sch/S_Polyhedron/S_PolyhedronVertex.hxx
  ${PROJECT_SOURCE_DIR}/include/sch/STP-BV/STP_BigSphere.h
  ${PROJECT_SOURCE_DIR}/include/sch/STP-BV/STP_BV.h
  ${PROJECT_SOURCE_DIR}/include/sch/STP-BV/STP_BV_P.h
  ${PROJECT_SOURCE_DIR}/include/sch/STP-BV/STP_Feature.h
  ${PROJECT_SOURCE_DIR}/include/sch/STP-BV/STP_SmallSphere.h
  ${PROJECT_SOURCE_DIR}/include/sch/STP-BV/STP_Torus.h
  ${PROJECT_SOURCE_DIR}/include/sch/STP-BV/STP_Feature.hxx
  BASE_DIRS
  ${PROJECT_SOURCE_DIR}/include)
jrl_add_export_component(NAME sch-core TARGETS sch-core)
