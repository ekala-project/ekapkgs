{
  lib,
  stdenv,
  stdenvNoCC,
  fetchFromGitHub,
  fetchPnpmDeps,
  nodejs,
  pnpm,
  pnpmConfigHook,
  cmake,
  ninja,
  pkg-config,
  assimp,
  boost,
  c-blosc,
  cacert,
  cereal,
  cgal,
  curl,
  dbus,
  expat,
  ffmpeg,
  fontconfig,
  freetype,
  glew,
  glfw3,
  glib,
  glib-networking,
  gmp,
  gstreamer,
  gtk3,
  hicolor-icon-theme,
  libGL,
  libharu,
  libnoise,
  libpng,
  libsecret,
  libsysprof-capture,
  libx11,
  makeFontsConf,
  mesa,
  mpfr,
  nanum,
  nlopt,
  opencascade-occt_7_6,
  opencv,
  openexr,
  openssl,
  openvdb,
  pango,
  shared-mime-info,
  systemdLibs,
  tbb,
  wayland,
  webkitgtk_4_1,
  wxwidgets_3_2,
  zlib,
  runCommand,
  desktop-file-utils,
}:

let
  caBundle = "${cacert}/etc/ssl/certs/ca-bundle.crt";
  fontsConf = makeFontsConf { fontDirectories = [ nanum ]; };
  # Use Mesa built against the same glibc as the slicer, even on newer hosts.
  mesaForBambu = mesa.override { withValgrind = false; };
  eglVendorDirs = lib.concatStringsSep ":" [
    "${mesaForBambu}/share/glvnd/egl_vendor.d"
    "${mesaForBambu.driverLink}/share/glvnd/egl_vendor.d"
    "/etc/glvnd/egl_vendor.d"
    "/usr/share/glvnd/egl_vendor.d"
  ];
  # Only build the OpenCV modules linked by the slicer. With LTO the
  # archiver fails to index libittnotify.a, leaving unresolved ITT symbols.
  opencvForBambu =
    (opencv.override {
      enableContrib = false;
      enableFfmpeg = false;
      enableGStreamer = false;
      enableLto = false;
    }).overrideAttrs
      (old: {
        cmakeEntries = (old.cmakeEntries or { }) // {
          BUILD_LIST = "core,imgproc,imgcodecs";
        };
      });
  wxGTK = wxwidgets_3_2.overrideAttrs (old: {
    configureFlags = old.configureFlags ++ [
      "--enable-debug=no"
      "--enable-privatefonts"
      "--enable-secretstore"
    ];
  });
in
stdenv.mkDerivation (finalAttrs: {
  pname = "bambu-studio";
  version = "02.09.02.65";

  src = fetchFromGitHub {
    owner = "bambulab";
    repo = "BambuStudio";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6Ai6R9dXF2UdLg8YCUdQumpo9k9Ctya4Uy4D/B5bEbc=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    ninja
    pkg-config
    gtk3.wrapGAppsHook
  ];

  buildInputs = [
    assimp
    boost.v1_83
    c-blosc
    cereal
    cgal.v5
    curl
    dbus
    expat
    ffmpeg
    fontconfig
    freetype
    glew
    glfw3
    glib
    glib-networking
    gmp.withCxx
    gstreamer
    gstreamer.plugins-base
    gstreamer.plugins-bad
    gstreamer.plugins-good
    gtk3
    hicolor-icon-theme
    libGL
    libharu
    libnoise
    libpng
    libsecret
    libsysprof-capture
    libx11
    mpfr
    nlopt
    opencascade-occt_7_6
    opencvForBambu
    openexr
    openssl
    openvdb
    pango
    systemdLibs
    tbb
    wayland
    webkitgtk_4_1
    wxGTK
    zlib
  ];

  postPatch = ''
    # Build the device UI separately, retaining the static HTML and C++ targets.
    web=src/slic3r/GUI/DeviceWeb/CMakeLists.txt
    grep -q '^# .* DeviceWebHtml:' "$web"
    sed -i '1,/^# .* DeviceWebHtml:/d' "$web"
    cp -r ${finalAttrs.passthru.devicePage} resources/web/device_page/dist

    # Link against the CMake targets exported by the system libraries.
    substituteInPlace cmake/modules/FindNLopt.cmake --replace-fail nlopt_cxx nlopt
    substituteInPlace src/slic3r/GUI/Overview/AssemblyStepsUtils.cpp \
      --replace-fail '<hpdf/hpdf.h>' '<hpdf.h>'
    substituteInPlace src/CMakeLists.txt src/slic3r/CMakeLists.txt src/libslic3r/CMakeLists.txt \
      --replace-fail ' cereal' ' cereal::cereal'
    substituteInPlace src/libslic3r/CMakeLists.txt \
      --replace-fail 'OpenCV REQUIRED core' 'OpenCV REQUIRED core imgproc imgcodecs' \
      --replace-fail opencv_world 'opencv_core opencv_imgproc opencv_imgcodecs'
    # The dynamic wxGTK build needs explicit WebKit linkage.
    substituteInPlace src/slic3r/CMakeLists.txt --replace-fail ' OSMesa)' ' webkit2gtk-4.1)'
    # Use EGL for CLI thumbnails to match GLEW and wxGTK. GLFW's version
    # (3.4) is not a valid OpenGL version.
    substituteInPlace src/BambuStudio.cpp \
      --replace-fail 'GLFW_CONTEXT_VERSION_MAJOR, gl_major' 'GLFW_CONTEXT_VERSION_MAJOR, 3' \
      --replace-fail 'GLFW_CONTEXT_VERSION_MINOR, gl_minor' 'GLFW_CONTEXT_VERSION_MINOR, 3' \
      --replace-fail GLFW_OSMESA_CONTEXT_API GLFW_EGL_CONTEXT_API
  '';

  env = {
    NLOPT = nlopt;
    NIX_CFLAGS_COMPILE = "-DBOOST_TIMER_ENABLE_DEPRECATED -DBOOST_LOG_DYN_LINK";
    NIX_LDFLAGS = "-ludev";
  };

  cmakeEntries = {
    SLIC3R_STATIC = false;
    SLIC3R_FHS = true;
    SLIC3R_GTK = "3";
    wxWidgets_CONFIG_EXECUTABLE = "${wxGTK}/bin/wx-config";
    # Use the included Eigen 3 headers because FindEigen3 cannot parse Eigen 5.
    CMAKE_DISABLE_FIND_PACKAGE_Eigen3 = true;
    # Use system FFmpeg.
    FLATPAK = true;
    # These become integer literals in the generated C++ header.
    BBL_RELEASE_TO_PUBLIC = "1";
    BBL_INTERNAL_TESTING = "0";
    # Upstream supports the bundled MCUT backend without experimental OpenMeshCraft.
    SLIC3R_ENABLE_OPENMESHCRAFT_BOOLEAN = false;
    SLIC3R_ALLOW_MCUT_BOOLEAN = true;
    LIBNOISE_INCLUDE_DIR = "${lib.getInclude libnoise}/include/noise";
    LIBNOISE_LIBRARY = "${lib.getLib libnoise}/lib/libnoise-static.a";
  };

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : "$out/lib"
      --prefix LD_PRELOAD : "${glew.out}/lib/libGLEW.so"
      --set-default __EGL_VENDOR_LIBRARY_DIRS "${eglVendorDirs}"
      --prefix XDG_DATA_DIRS : "${shared-mime-info}/share"
      --set-default SSL_CERT_FILE ${caBundle}
      --set-default CURL_CA_BUNDLE ${caBundle}
      --set FONTCONFIG_FILE "${fontsConf}"
      --set-default WEBKIT_DISABLE_COMPOSITING_MODE 1
      --set-default WEBKIT_DISABLE_DMABUF_RENDERER 1
    )
  '';

  passthru = {
    ekapkgs-update.version-regex = "^v([0-9]+(?:\\.[0-9]+){3})$";

    devicePage = stdenvNoCC.mkDerivation (web: {
      pname = "bambu-studio-device-page";
      inherit (finalAttrs) version src;
      sourceRoot = "${web.src.name}/src/slic3r/GUI/DeviceWeb/device_page";

      pnpmDeps = fetchPnpmDeps {
        inherit (web)
          pname
          version
          src
          sourceRoot
          ;
        pnpm = pnpm.v10;
        fetcherVersion = 3;
        hash = "sha256-FZEDKgMBXXUkxTa2py7O0cE8GzW8P/D02/FgkTKShp0=";
      };

      nativeBuildInputs = [
        nodejs
        pnpm.v10
        pnpmConfigHook
      ];

      buildPhase = ''
        runHook preBuild
        pnpm run build
        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall
        cp -r dist "$out"
        runHook postInstall
      '';
    });

    tests.smoke =
      runCommand "bambu-studio-smoke"
        {
          nativeBuildInputs = [ desktop-file-utils ];
        }
        ''
          export HOME="$TMPDIR"
          pkg=${finalAttrs.finalPackage}
          desktop-file-validate "$pkg/share/applications/BambuStudio.desktop"
          test -s "$pkg/share/icons/hicolor/128x128/apps/BambuStudio.png"
          test -s "$pkg/share/BambuStudio/profiles/BBL.json"
          test -s "$pkg/share/BambuStudio/web/device_page/dist/index.html"
          test -s "$pkg/share/BambuStudio/web/device_page_html/ams_hotend.html"
          "$pkg/bin/bambu-studio" --help > help
          grep -Fx "BambuStudio-${finalAttrs.version}:" help
          "$pkg/bin/bambu-studio" --info "$pkg/share/BambuStudio/model/Bambu_Cube.stl" > info
          grep -Fx 'manifold = yes' info
          touch "$out"
        '';
  };

  meta = {
    description = "3D model slicer for Bambu Lab printers";
    homepage = "https://github.com/bambulab/BambuStudio";
    changelog = "https://github.com/bambulab/BambuStudio/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      agpl3Plus
      # The application can download and load a proprietary networking plugin.
      unfree
    ];
    platforms = lib.platforms.linux;
    mainProgram = "bambu-studio";
  };
})
