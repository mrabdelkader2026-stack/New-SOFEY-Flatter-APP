cmake_minimum_required(VERSION 3.16)
project(sofeyllama LANGUAGES C CXX)

# Path to the llama.cpp source tree (pinned checkout, not vendored in this repo).
set(LLAMA_CPP_DIR "${CMAKE_CURRENT_SOURCE_DIR}/llama.cpp" CACHE PATH "llama.cpp source directory")

set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

# Static llama.cpp + ggml, linked into one shared library so Dart only needs
# a single .so with a tiny, stable C ABI (see sofey_llm.h).
set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_TOOLS OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_SERVER OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_COMMON OFF CACHE BOOL "" FORCE)
set(LLAMA_CURL OFF CACHE BOOL "" FORCE)
set(GGML_OPENMP OFF CACHE BOOL "" FORCE)
set(GGML_CCACHE OFF CACHE BOOL "" FORCE)

add_subdirectory(${LLAMA_CPP_DIR} ${CMAKE_BINARY_DIR}/llama.cpp EXCLUDE_FROM_ALL)

add_library(sofeyllama SHARED sofey_llm.c)
target_include_directories(sofeyllama PRIVATE
    ${LLAMA_CPP_DIR}/include
    ${LLAMA_CPP_DIR}/ggml/include
)
target_compile_options(sofeyllama PRIVATE -Wno-deprecated-declarations)
target_link_libraries(sofeyllama PRIVATE llama ggml)

if(ANDROID)
    target_link_libraries(sofeyllama PRIVATE log)
else()
    target_link_libraries(sofeyllama PRIVATE dl m pthread)
endif()
