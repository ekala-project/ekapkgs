{
  lib,
  stdenv,
  fetchFromGitea,
  boost,
  ceres-solver,
  cmake,
  dbus,
  draco,
  ffmpeg,
  fftw,
  freetype,
  gettext,
  glew,
  gmp,
  jemalloc,
  libdecor,
  libepoxy,
  libffi,
  libGL,
  libGLU,
  libharu,
  libjack2,
  libjpeg,
  libpng,
  libsamplerate,
  libsndfile,
  libspnav,
  libtiff,
  libwebp,
  libx11,
  libxext,
  libxi,
  libxkbcommon,
  libxrender,
  libxxf86vm,
  llvmPackages,
  makeWrapper,
  meshoptimizer,
  onetbb,
  openal,
  opencolorio,
  openexr,
  openimageio,
  openjpeg,
  openpgl,
  opensubdiv,
  openxr-loader,
  pkg-config,
  potrace,
  pugixml,
  python313Packages,
  rubberband,
  shaderc,
  vulkan-headers,
  vulkan-loader,
  wayland,
  wayland-protocols,
  wayland-scanner,
  zlib,
  zstd,
  jackaudioSupport ? false,
  spaceNavSupport ? stdenv.hostPlatform.isLinux,
  waylandSupport ? stdenv.hostPlatform.isLinux,
}:

let
  # Blender 5.2 checks the interpreter ABI at configure time.
  python3Packages = python313Packages;
  python3 = python3Packages.python;

  # embree's ispc dep can't find TBB; disable until fixed upstream
  embreeSupport = false;
  vulkanSupport = !stdenv.hostPlatform.isDarwin;

  libdecor' = libdecor.overrideAttrs (old: {
    # Blender uses private APIs, need to patch to expose them
    patches = (old.patches or [ ]) ++ [ ./libdecor.patch ];
  });
in

stdenv.mkDerivation (finalAttrs: {
  pname = "blender";
  version = "5.2.3";

  src = fetchFromGitea {
    name = "source";
    domain = "projects.blender.org";
    owner = "blender";
    repo = "blender";
    tag = "v${finalAttrs.version}";
    forceFetchGit = true;
    fetchLFS = true;
    hash = "sha256-auBd3YaQ3NvzsMoI7rDcaI1m6XVT6o9p6heKtAzZnI4=";
  };

  patches = [
    ./eigen-3-compat.patch
  ];

  postPatch = ''
    # The CMake hook passes cmakeEntries before -C. Use Blender's release
    # settings as defaults so they cannot re-enable unavailable features.
    substituteInPlace build_files/cmake/config/blender_release.cmake \
      --replace-fail 'CACHE BOOL "" FORCE)' 'CACHE BOOL "")'

    substituteInPlace intern/ghost/intern/GHOST_SystemPathsUnix.cc \
      --replace-fail \
        'static const char *static_libs_path = PREFIX "/" BLENDER_INSTALL_LIBDIR;' \
        'static const char *static_libs_path = BLENDER_INSTALL_LIBDIR;'
  '';

  env.NIX_CFLAGS_COMPILE = "-I${python3}/include/${python3.libPrefix}";

  cmakeEntries = {
    PYTHON_INCLUDE_DIR = "${python3}/include/${python3.libPrefix}";
    PYTHON_LIBPATH = "${python3}/lib";
    PYTHON_LIBRARY = "${python3.libPrefix}";
    PYTHON_NUMPY_INCLUDE_DIRS = "${python3Packages.numpy}/${python3.sitePackages}/numpy/_core/include";
    PYTHON_NUMPY_PATH = "${python3Packages.numpy}/${python3.sitePackages}";
    PYTHON_VERSION = "${python3.pythonVersion}";
    WITH_BUILDINFO = false;
    WITH_CPU_CHECK = false;
    WITH_CYCLES_CUDA_BINARIES = false;
    WITH_CYCLES_DEVICE_CUDA = false;
    WITH_CYCLES_DEVICE_HIP = false;
    WITH_CYCLES_DEVICE_HIPRT = false;
    WITH_CYCLES_HIP_BINARIES = false;
    WITH_CYCLES_ONEAPI_BINARIES = false;
    WITH_CYCLES_DEVICE_ONEAPI = false;
    WITH_CYCLES_DEVICE_OPTIX = false;
    WITH_CYCLES_EMBREE = embreeSupport;
    WITH_CYCLES_OSL = false;
    WITH_CYCLES_PARALLEL_DEVICE_KERNEL_BUILD = true;
    WITH_DOC_MANPAGE = false;
    WITH_HYDRA = false;
    WITH_INSTALL_PORTABLE = false;
    WITH_JACK = jackaudioSupport;
    WITH_LIBS_PRECOMPILED = false;
    WITH_MATERIALX = false;
    WITH_OPENIMAGEDENOISE = false;
    WITH_PIPEWIRE = false;
    WITH_PULSEAUDIO = false;
    WITH_PYTHON_INSTALL = false;
    WITH_PYTHON_INSTALL_NUMPY = false;
    WITH_PYTHON_INSTALL_REQUESTS = false;
    WITH_STRICT_BUILD_OPTIONS = true;
    WITH_SYSTEM_GLOG = true;
    WITH_USD = false;
    WITH_ALEMBIC = false;
    WITH_MANIFOLD = false;
    WITH_OPENVDB = false;
    WITH_OPENVDB_BLOSC = false;
    WITH_NANOVDB = false;
  };

  cmakeFlags = [
    "-C../build_files/cmake/config/blender_release.cmake"
  ]
  ++ lib.optionals waylandSupport [
    (lib.cmakeBool "WITH_GHOST_WAYLAND" true)
    (lib.cmakeBool "WITH_GHOST_WAYLAND_DYNLOAD" false)
  ]
  ++ lib.optionals stdenv.cc.isClang [
    (lib.cmakeFeature "PYTHON_LINKFLAGS" "")
  ];

  preConfigure = ''
    (
      expected_python_version=$(grep -E --only-matching 'set\(_PYTHON_VERSION_SUPPORTED [0-9.]+\)' build_files/cmake/Modules/FindPythonLibsUnix.cmake | grep -E --only-matching '[0-9.]+')
      actual_python_version=$(python -c 'import sys; print(".".join(map(str, sys.version_info[0:2])))')
      if ! [[ "$actual_python_version" = "$expected_python_version" ]]; then
        echo "wrong Python version, expected '$expected_python_version', got '$actual_python_version'" >&2
        exit 1
      fi
    )
  '';

  postConfigure = ''
    # OpenShadingLanguage is optional and is not packaged here. Catch a
    # future release preset that starts forcing it on again.
    grep -Fxq 'WITH_CYCLES_OSL:BOOL=OFF' CMakeCache.txt
  '';

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    llvmPackages.llvm.dev
    makeWrapper
    pkg-config
    python3
    python3Packages.wrapPython
  ]
  ++ lib.optionals waylandSupport [
    wayland-scanner
  ];

  buildInputs = [
    boost
    ceres-solver
    draco
    ffmpeg.v7
    fftw
    fftw.float
    freetype
    gettext
    glew
    gmp.withCxx
    jemalloc
    libepoxy
    libharu
    libjpeg
    libpng
    libsamplerate
    libsndfile
    libtiff
    libwebp
    meshoptimizer
    opencolorio
    openexr
    openimageio
    openjpeg
    openpgl
    opensubdiv
    onetbb
    # openvdb disabled due to tbb build failure
    openxr-loader
    potrace
    pugixml
    python3
    rubberband
    zlib
    zstd
  ]
  # embree disabled due to ispc TBB build failure
  ++ [
    libGL
    libGLU
    libx11
    libxext
    libxi
    libxrender
    libxxf86vm
    openal
  ]
  ++ lib.optionals waylandSupport [
    dbus
    libdecor'
    libffi
    libxkbcommon
    wayland
    wayland-protocols
    wayland-scanner.dev
  ]
  ++ lib.optional jackaudioSupport libjack2
  ++ lib.optional spaceNavSupport libspnav
  ++ lib.optionals vulkanSupport [
    shaderc
    vulkan-headers
    vulkan-loader
  ];

  pythonPath =
    let
      ps = python3Packages;
    in
    [
      ps.cattrs
      ps.numpy
      ps.requests
      ps.zstandard
    ];

  blenderExecutable = placeholder "out" + "/bin/blender";

  postInstall = ''
    buildPythonPath "''${pythonPath[*]}"
    wrapProgram $blenderExecutable \
      --prefix PATH : $program_PATH \
      --prefix PYTHONPATH : "$program_PYTHONPATH" \
      --add-flags '--python-use-system-env'
  '';

  meta = {
    description = "3D Creation/Animation/Publishing System";
    homepage = "https://www.blender.org";
    license = with lib.licenses; [ gpl2Plus ];
    donationPage = "https://fund.blender.org/";
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
    mainProgram = "blender";
  };
})
