{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  gettext,
  pkg-config,
  libsolv,
  openssl,
  check,
  json_c,
  libmodulemd,
  util-linux,
  sqlite,
  librepo,
  libyaml,
  rpm,
  zchunk,
  cppunit,
  python3,
  swig,
  pcre2,
  sphinx,
}:

let
  # libdnf uses libsolv's rpm support (e.g. solv/pool_parserpmrichdep.h)
  libsolvWithRpm = libsolv.override { withRpm = true; };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "libdnf";
  version = "0.77.0";

  outputs = [
    "out"
    "dev"
    "py"
  ];

  src = fetchFromGitHub {
    owner = "rpm-software-management";
    repo = "libdnf";
    tag = finalAttrs.version;
    hash = "sha256-wZSxABUf/wL8YTt3D2sRI7agVm/BbEEQHSoVC1VyE14=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    gettext
    pkg-config
    python3
    sphinx
    swig
  ];

  buildInputs = [
    check
    cppunit
    openssl
    json_c
    util-linux
    libyaml
    libmodulemd
    zchunk
    python3
    pcre2.dev
  ];

  propagatedBuildInputs = [
    sqlite
    libsolvWithRpm
    librepo
    rpm
  ];

  # See https://github.com/NixOS/nixpkgs/issues/107430
  prePatch = ''
    cp ${libsolvWithRpm}/share/cmake/Modules/FindLibSolv.cmake cmake/modules/
  '';

  patches = [ ./fix-python-install-dir.patch ];

  postPatch = ''
    # https://github.com/rpm-software-management/libdnf/issues/1518
    substituteInPlace libdnf/libdnf.pc.in \
      --replace '$'{prefix}/@CMAKE_INSTALL_LIBDIR@ @CMAKE_INSTALL_FULL_LIBDIR@
    substituteInPlace cmake/modules/FindPythonInstDir.cmake \
      --replace "@PYTHON_INSTALL_DIR@" "$out/${python3.sitePackages}"
  '';

  cmakeEntries = {
    WITH_GTKDOC = false;
    WITH_HTML = false;
    PYTHON_DESIRED = lib.head (lib.splitString "." python3.version);
  };

  postInstall = ''
    rm -r $out/${python3.sitePackages}/hawkey/test
  '';

  postFixup = ''
    moveToOutput "lib/${python3.libPrefix}" "$py"
  '';

  meta = {
    description = "Package management library";
    homepage = "https://github.com/rpm-software-management/libdnf";
    changelog = "https://github.com/rpm-software-management/libdnf/releases/tag/${finalAttrs.version}";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
