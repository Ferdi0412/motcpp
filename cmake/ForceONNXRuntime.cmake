# This is adapted from another project by Geekgineer - YOLOs-CPP
# See: https://github.com/Geekgineer/YOLOs-CPP/blob/main/CMakeLists.txt
# ============================================================================
# ONNX Runtime
# ============================================================================
if(NOT DEFINED ONNXRUNTIME_DIR)
    # Try to find ONNX Runtime in common locations (platform-specific)
    if(WIN32)
        set(ONNXRUNTIME_SEARCH_PATHS
            "${CMAKE_SOURCE_DIR}/onnxruntime-win-x64-1.20.1"
            "${CMAKE_SOURCE_DIR}/onnxruntime-win-x64-gpu-1.20.1"
            "${CMAKE_SOURCE_DIR}/onnxruntime"
            "$ENV{ONNXRUNTIME_DIR}"
            "$ENV{PROGRAMFILES}/onnxruntime"
        )
    elseif(APPLE)
        set(ONNXRUNTIME_SEARCH_PATHS
            "${CMAKE_SOURCE_DIR}/onnxruntime-osx-arm64-1.20.1"
            "${CMAKE_SOURCE_DIR}/onnxruntime-osx-x86_64-1.20.1"
            "${CMAKE_SOURCE_DIR}/onnxruntime"
            "/opt/onnxruntime"
            "$ENV{ONNXRUNTIME_DIR}"
        )
    else()
        set(ONNXRUNTIME_SEARCH_PATHS
            "${CMAKE_SOURCE_DIR}/onnxruntime-linux-x64-1.20.1"
            "${CMAKE_SOURCE_DIR}/onnxruntime-linux-x64-gpu-1.20.1"
            "${CMAKE_SOURCE_DIR}/onnxruntime"
            "/opt/onnxruntime"
            "$ENV{ONNXRUNTIME_DIR}"
        )
    endif()
    
    foreach(path ${ONNXRUNTIME_SEARCH_PATHS})
        if(EXISTS "${path}/include/onnxruntime_cxx_api.h")
            set(ONNXRUNTIME_DIR "${path}")
            break()
        endif()
    endforeach()
endif()

# Convert relative path to absolute (relative paths are resolved from CMAKE_CURRENT_BINARY_DIR)
if(ONNXRUNTIME_DIR AND NOT IS_ABSOLUTE "${ONNXRUNTIME_DIR}")
    get_filename_component(ONNXRUNTIME_DIR "${ONNXRUNTIME_DIR}" ABSOLUTE BASE_DIR "${CMAKE_CURRENT_BINARY_DIR}")
endif()

if(NOT ONNXRUNTIME_DIR OR NOT EXISTS "${ONNXRUNTIME_DIR}/include")
    message(FATAL_ERROR 
        "ONNX Runtime not found!\n"
        "Please set ONNXRUNTIME_DIR to your ONNX Runtime installation:\n"
        "  cmake .. -DONNXRUNTIME_DIR=/path/to/onnxruntime\n"
        "Or download it from: https://github.com/microsoft/onnxruntime/releases"
    )
endif()

message(STATUS "ONNX Runtime: ${ONNXRUNTIME_DIR}")

# ============================================================================
# ONNX Runtime Library
# ============================================================================
if(UNIX AND NOT APPLE)
    set(ONNXRUNTIME_LIB "${ONNXRUNTIME_DIR}/lib/libonnxruntime.so")
    message(STATUS "Platform: Linux")
elseif(APPLE)
    set(ONNXRUNTIME_LIB "${ONNXRUNTIME_DIR}/lib/libonnxruntime.dylib")
    message(STATUS "Platform: macOS")
elseif(WIN32)
    set(ONNXRUNTIME_LIB "${ONNXRUNTIME_DIR}/lib/onnxruntime.lib")
    message(STATUS "Platform: Windows")
endif()

# ============================================================================
# Find Headers and Libraries
# ============================================================================
set(ONNXRUNTIME_INCLUDE_DIR "${ONNXRUNTIME_DIR}/include")
set(ONNXRUNTIME_LIB_DIR "${ONNXRUNTIME_DIR}/lib")

# Verify paths exist
if(NOT EXISTS "${ONNXRUNTIME_INCLUDE_DIR}/onnxruntime_cxx_api.h")
    message(FATAL_ERROR "ONNX Runtime headers not found at ${ONNXRUNTIME_INCLUDE_DIR}")
endif()

# Find library file
if(WIN32)
    set(ONNXRUNTIME_LIB_NAME "onnxruntime")
    set(ONNXRUNTIME_LIB_PREFIX "")
    set(ONNXRUNTIME_LIB_EXT ".lib")
    # Also check for DLL
    file(GLOB ONNXRUNTIME_DLL_FILES "${ONNXRUNTIME_LIB_DIR}/*${ONNXRUNTIME_LIB_NAME}*.dll")
else()
    set(ONNXRUNTIME_LIB_NAME "onnxruntime")
    set(ONNXRUNTIME_LIB_PREFIX "lib")
    if(APPLE)
        set(ONNXRUNTIME_LIB_EXT ".dylib")
    else()
        set(ONNXRUNTIME_LIB_EXT ".so")
    endif()
endif()

# Find the actual library file (prefer shared library)
# Try with prefix first (libonnxruntime.so on Linux)
file(GLOB ONNXRUNTIME_LIB_FILES "${ONNXRUNTIME_LIB_DIR}/${ONNXRUNTIME_LIB_PREFIX}${ONNXRUNTIME_LIB_NAME}${ONNXRUNTIME_LIB_EXT}*")
if(NOT ONNXRUNTIME_LIB_FILES)
    # Try without prefix
    file(GLOB ONNXRUNTIME_LIB_FILES "${ONNXRUNTIME_LIB_DIR}/*${ONNXRUNTIME_LIB_NAME}*${ONNXRUNTIME_LIB_EXT}*")
endif()


if(ONNXRUNTIME_LIB_FILES)
    # Prefer the actual library file (not symlink) if possible
    set(ONNXRUNTIME_LIBRARY "")
    foreach(lib_file ${ONNXRUNTIME_LIB_FILES})
        get_filename_component(lib_name "${lib_file}" NAME)
        # Prefer the main .so file (not versioned symlinks like .so.1.20.1)
        if(lib_name MATCHES "^${ONNXRUNTIME_LIB_PREFIX}${ONNXRUNTIME_LIB_NAME}${ONNXRUNTIME_LIB_EXT}$" AND NOT ONNXRUNTIME_LIBRARY)
            set(ONNXRUNTIME_LIBRARY "${lib_file}")
        endif()
    endforeach()
    # If no exact match found, use the first one (usually the main library)
    if(NOT ONNXRUNTIME_LIBRARY)
        list(GET ONNXRUNTIME_LIB_FILES 0 ONNXRUNTIME_LIBRARY)
    endif()
else()
    # Try without extension (for static libs or different naming)
    file(GLOB ONNXRUNTIME_LIB_FILES "${ONNXRUNTIME_LIB_DIR}/*${ONNXRUNTIME_LIB_NAME}*")
    if(ONNXRUNTIME_LIB_FILES)
        list(GET ONNXRUNTIME_LIB_FILES 0 ONNXRUNTIME_LIBRARY)
    else()
        message(FATAL_ERROR "ONNX Runtime library not found in ${ONNXRUNTIME_LIB_DIR}")
        message(FATAL_ERROR "  Searched for: ${ONNXRUNTIME_LIB_PREFIX}${ONNXRUNTIME_LIB_NAME}${ONNXRUNTIME_LIB_EXT}*")
        message(FATAL_ERROR "  Directory contents:")
        file(GLOB dir_contents "${ONNXRUNTIME_LIB_DIR}/*")
        foreach(item ${dir_contents})
            message(FATAL_ERROR "    ${item}")
        endforeach()
    endif()
endif()

message(STATUS "ONNX Runtime found:")
message(STATUS "  Include: ${ONNXRUNTIME_INCLUDE_DIR}")
message(STATUS "  Library: ${ONNXRUNTIME_LIBRARY}")

# Export variables
set(ONNXRUNTIME_INCLUDE_DIR "${ONNXRUNTIME_INCLUDE_DIR}" CACHE PATH "ONNX Runtime include directory")
set(ONNXRUNTIME_LIBRARY "${ONNXRUNTIME_LIBRARY}" CACHE FILEPATH "ONNX Runtime library")
set(ONNXRUNTIME_FOUND TRUE CACHE BOOL "ONNX Runtime found")