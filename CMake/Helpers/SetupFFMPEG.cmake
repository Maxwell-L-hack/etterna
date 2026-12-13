include(ExternalProject)

set(FFMPEG_ROOT "${PROJECT_BINARY_DIR}/ffmpeg_dl/ffmpeg-2.1.3-src")
set(FFMPEG_BIN  "${PROJECT_BINARY_DIR}/ffmpeg_dl/ffmpeg_dl-build")

set(FFMPEG_CONFIGURE_ARGS
  "--disable-programs"
  "--disable-doc"
  "--disable-debug"
  "--disable-avdevice"
  "--disable-swresample"
  "--disable-postproc"
  "--disable-avfilter"
  "--disable-shared"
  "--enable-static")

if(CMAKE_POSITION_INDEPENDENT_CODE)
    list(APPEND FFMPEG_CONFIGURE_ARGS "--enable-pic")
endif()

if (UNIX)
  # TODO: Figure out how to build with hardware video acceleration.
  # These options cause link issues when not disabled.
  list(APPEND FFMPEG_CONFIGURE_ARGS "--disable-vaapi" "--disable-vdpau")
endif()

if(APPLE)
  if(CMAKE_HOST_SYSTEM_PROCESSOR STREQUAL "arm64")
    list(APPEND FFMPEG_CONFIGURE_ARGS
      "--arch=arm64"
      "--cc=clang -arch arm64"
      "--enable-neon")
  else()
    list(APPEND FFMPEG_CONFIGURE_ARGS
      "--arch=x86_64"
      "--cc=clang -arch x86_64"
      "--enable-sse")
  endif()
  list(APPEND FFMPEG_CONFIGURE_ARGS
    "--extra-cflags=-mmacosx-version-min=10.8 -w -Wno-error=incompatible-function-pointer-types")
else()
  list(APPEND FFMPEG_CONFIGURE_ARGS "--cc=${CMAKE_C_COMPILER}" "--extra-cflags=-w")
endif()
list(APPEND FFMPEG_CONFIGURE_ARGS "--enable-gpl")

list(APPEND FFMPEG_BUILD_LIBS
"${FFMPEG_BIN}/libavformat/libavformat.a"
"${FFMPEG_BIN}/libavcodec/libavcodec.a"
"${FFMPEG_BIN}/libswscale/libswscale.a"
"${FFMPEG_BIN}/libavutil/libavutil.a")


ExternalProject_Add(ffmpeg_dl
    PREFIX ${PROJECT_BINARY_DIR}/ffmpeg_dl
    GIT_REPOSITORY "https://github.com/etternagame/ffmpeg.git"
    GIT_PROGRESS TRUE
    GIT_SHALLOW TRUE
    GIT_TAG "n2.1.3"
    
    BUILD_BYPRODUCTS ${FFMPEG_BUILD_LIBS}
    SOURCE_DIR ${FFMPEG_ROOT}
    BINARY_DIR ${FFMPEG_BIN}
    CONFIGURE_COMMAND "${FFMPEG_ROOT}/configure" ${FFMPEG_CONFIGURE_ARGS}
    BUILD_COMMAND make -j2
    UPDATE_COMMAND ""
    INSTALL_COMMAND ""
    TEST_COMMAND "")

add_library(ffmpeg INTERFACE)
add_dependencies(ffmpeg ffmpeg_dl)
target_link_libraries(ffmpeg INTERFACE ${FFMPEG_BUILD_LIBS})

target_include_directories(ffmpeg INTERFACE ${FFMPEG_ROOT})
target_include_directories(ffmpeg INTERFACE ${FFMPEG_BIN})
