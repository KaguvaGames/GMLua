cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: Lua 5.4.8 (PUC-Rio, MIT), vendored unmodified in third_party/lua/src.
#
#  - Pinned version: 5.4.8. The .c/.h files are byte-identical to lua/lua tag v5.4.8 (git blob hashes checked).
#    To upgrade: replace third_party/lua/src with the new release's src/ (without lua.c / luac.c) and update
#    README.md and LUA_PINNED_VERSION below.
#  - Lua is compiled as C++ (LANGUAGE CXX): its errors then unwind with C++ exceptions instead of longjmp, so they
#    can cross our C++ code safely (destructors run).
#  - An OBJECT library whose objects go straight into the extension: on iOS the extension is itself a static library
#    (xcframework), and a static library never absorbs the static libraries it links. No extra runtime files.
# =============================================================================

set(LUA_PINNED_VERSION "5.4.8")
set(_LUA_SRC "${CMAKE_CURRENT_LIST_DIR}/lua/src")

file(GLOB _LUA_C CONFIGURE_DEPENDS "${_LUA_SRC}/*.c")
list(FILTER _LUA_C EXCLUDE REGEX "/(lua|luac|onelua)\\.c$")
set_source_files_properties(${_LUA_C} PROPERTIES LANGUAGE CXX)

add_library(lua_objects OBJECT ${_LUA_C})
set_target_properties(lua_objects PROPERTIES POSITION_INDEPENDENT_CODE ON)
target_include_directories(lua_objects PUBLIC "${_LUA_SRC}")

# Platform configuration (luaconf.h). No dlopen anywhere: C modules are not part of the sandbox story.
if(WIN32)
  target_compile_definitions(lua_objects PUBLIC _CRT_SECURE_NO_WARNINGS)
elseif(APPLE)
  if((CMAKE_OSX_SYSROOT MATCHES "iphone") OR (CMAKE_SYSTEM_NAME STREQUAL "iOS") OR (CMAKE_OSX_SYSROOT MATCHES "appletv"))
    target_compile_definitions(lua_objects PUBLIC LUA_USE_IOS LUA_USE_POSIX)   # no system() on iOS
  else()
    target_compile_definitions(lua_objects PUBLIC LUA_USE_POSIX)
  endif()
else()
  target_compile_definitions(lua_objects PUBLIC LUA_USE_POSIX)               # Linux, Android
endif()
# 32-bit Android before API 24 has no fseeko/ftello for 64-bit file offsets: keep 32-bit offsets there.
if(ANDROID AND CMAKE_SIZEOF_VOID_P EQUAL 4)
  target_compile_definitions(lua_objects PRIVATE _FILE_OFFSET_BITS=32)
endif()

# Linux and iOS (harmless on a Mac): GameMaker ships included files with lower-case names; Lua's own file opens then find them too.
if(CMAKE_SYSTEM_NAME STREQUAL "Linux" OR APPLE) # an iPhone build may call itself "Darwin"
  target_compile_options(lua_objects PRIVATE "SHELL:-include \"${CMAKE_CURRENT_LIST_DIR}/lua_fopen_linux.h\"")
endif()

# Lua's own code: its warnings are not ours to fix.
if(MSVC)
  target_compile_options(lua_objects PRIVATE /W0 /EHsc)
else()
  target_compile_options(lua_objects PRIVATE -w)
endif()

if(DEFINED EXT_MAIN_TARGET)
  set(_EXT_TARGET ${EXT_MAIN_TARGET})
else()
  set(_EXT_TARGET ${PROJECT_NAME})
endif()
target_sources(${_EXT_TARGET} PRIVATE $<TARGET_OBJECTS:lua_objects>)

# Usage requirements only (headers, luaconf.h defines): the objects are added above, not linked
add_library(ext_third_party INTERFACE)
target_include_directories(ext_third_party INTERFACE "${_LUA_SRC}")
get_target_property(_LUA_DEFS lua_objects INTERFACE_COMPILE_DEFINITIONS)
if(_LUA_DEFS)
  target_compile_definitions(ext_third_party INTERFACE ${_LUA_DEFS})
endif()
target_compile_definitions(ext_third_party INTERFACE LUA_PINNED_VERSION="${LUA_PINNED_VERSION}")

# Nothing to copy next to the extension.
set(_EXT_TP_RUNTIME_DLLS "" PARENT_SCOPE)
