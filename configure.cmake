include("${SETTINGS_FILE}")

if(PHASE STREQUAL "configure")
    file(MAKE_DIRECTORY "${BINARY_DIR}")
    set(override_file "${BINARY_DIR}/normalize-pcre-output.cmake")
    file(WRITE "${override_file}" [=[
function(_normalize_pcre_output_name)
    if(TARGET pcre2-8-shared)
        set_target_properties(pcre2-8-shared PROPERTIES
            OUTPUT_NAME "pcre"
            RUNTIME_OUTPUT_NAME "pcre"
            ARCHIVE_OUTPUT_NAME "pcre"
            DEBUG_POSTFIX ""
            RELEASE_POSTFIX ""
            SUFFIX ".dll")
    endif()
endfunction()
cmake_language(DEFER CALL _normalize_pcre_output_name)
]=])
    set(configure_args
        -G Ninja
        "-DCMAKE_BUILD_TYPE=${CMAKE_BUILD_TYPE}"
        "-DCMAKE_INSTALL_PREFIX=${PCRE_INSTALL_DIR}"
        "-DCMAKE_PROJECT_PCRE2_INCLUDE=${override_file}"
        "-DBUILD_SHARED_LIBS=ON"
        "-DBUILD_STATIC_LIBS=OFF"
        "-DPCRE2_BUILD_PCRE2_8=ON"
        "-DPCRE2_BUILD_PCRE2_16=OFF"
        "-DPCRE2_BUILD_PCRE2_32=OFF"
        "-DPCRE2_BUILD_PCRE2GREP=OFF"
        "-DPCRE2_BUILD_TESTS=OFF"
        "-DPCRE2_SUPPORT_UNICODE=ON"
        "-DPCRE2_SUPPORT_JIT=OFF"
        "-DPCRE2_STATIC_RUNTIME=OFF")
    if(CMAKE_C_COMPILER)
        list(APPEND configure_args "-DCMAKE_C_COMPILER=${CMAKE_C_COMPILER}")
    endif()
    if(CMAKE_RC_COMPILER)
        list(APPEND configure_args "-DCMAKE_RC_COMPILER=${CMAKE_RC_COMPILER}")
    endif()
    if(CMAKE_MAKE_PROGRAM)
        list(APPEND configure_args "-DCMAKE_MAKE_PROGRAM=${CMAKE_MAKE_PROGRAM}")
    endif()
    if(MSVC)
        if(CMAKE_BUILD_TYPE STREQUAL "Debug")
            list(APPEND configure_args "-DCMAKE_C_FLAGS_DEBUG=/MDd /Zi /Ob0 /Od /RTC1")
            list(APPEND configure_args "-DCMAKE_SHARED_LINKER_FLAGS_DEBUG=/DEBUG")
        else()
            list(APPEND configure_args "-DCMAKE_C_FLAGS_RELEASE=/MD /O2 /Ob2 /DNDEBUG")
        endif()
    endif()
    execute_process(
        COMMAND "${CMAKE_COMMAND}" -S "${SOURCE_DIR}" -B "${BINARY_DIR}" ${configure_args}
        RESULT_VARIABLE result)
    if(NOT result EQUAL 0)
        message(FATAL_ERROR "pcre configure failed with exit code ${result}")
    endif()
elseif(PHASE STREQUAL "build")
    execute_process(
        COMMAND "${CMAKE_COMMAND}" --build "${BINARY_DIR}" --parallel "${PCRE_JOBS}"
        RESULT_VARIABLE result)
    if(NOT result EQUAL 0)
        message(FATAL_ERROR "pcre build failed with exit code ${result}")
    endif()
elseif(PHASE STREQUAL "install")
    execute_process(
        COMMAND "${CMAKE_COMMAND}" --install "${BINARY_DIR}"
        RESULT_VARIABLE result)
    if(NOT result EQUAL 0)
        message(FATAL_ERROR "pcre install failed with exit code ${result}")
    endif()
    if(MSVC AND EXISTS "${BINARY_DIR}/pcre.pdb")
        file(COPY_FILE "${BINARY_DIR}/pcre.pdb" "${PCRE_INSTALL_DIR}/bin/pcre.pdb")
    endif()
else()
    message(FATAL_ERROR "Unknown PHASE: ${PHASE}")
endif()
