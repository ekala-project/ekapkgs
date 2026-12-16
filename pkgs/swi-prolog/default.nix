{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja ? null,
  pkg-config,

  libxcrypt ? null,
  zlib,
  openssl,
  gmp,
  gperftools,
  libedit,
  utf8proc,
  libarchive ? null,

  withDb ? false,
  db ? null,

  withJava ? false,
  java ? null,

  withOdbc ? false,
  unixodbc ? null,

  withPcre ? true,
  pcre2 ? null,

  withPython ? false,
  python3 ? null,

  withYaml ? true,
  libyaml ? null,

  withGui ? false,
  libxpm ? null,
  libxext ? null,
  libxft ? null,
  libxinerama ? null,
  libjpeg ? null,
  libxt ? null,
  libsm ? null,
  freetype ? null,
  fontconfig ? null,

  withNativeCompiler ? true,

  extraPacks ? [ ],
}:

let
  packInstall = swiplPath: pack: ''
    ${swiplPath}/bin/swipl -g "pack_install(${pack}, [package_directory(\"${swiplPath}/lib/swipl/extra-pack\"), silent(true), interactive(false), git(false)])." -t "halt."
  '';
  optionalDependencies =
    [ ]
    ++ lib.optionals (withDb && db != null) [ db ]
    ++ lib.optionals (withJava && java != null) [ java ]
    ++ lib.optionals (withOdbc && unixodbc != null) [ unixodbc ]
    ++ lib.optionals (withPcre && pcre2 != null) [ pcre2 ]
    ++ lib.optionals (withPython && python3 != null) [ python3 ]
    ++ lib.optionals (withYaml && libyaml != null) [ libyaml ]
    ++ lib.optionals (withGui && !stdenv.hostPlatform.isDarwin) (
      lib.optionals (libxt != null) [ libxt ]
      ++ lib.optionals (libxext != null) [ libxext ]
      ++ lib.optionals (libxpm != null) [ libxpm ]
      ++ lib.optionals (libxft != null) [ libxft ]
      ++ lib.optionals (libxinerama != null) [ libxinerama ]
      ++ lib.optionals (libjpeg != null) [ libjpeg ]
      ++ lib.optionals (libsm != null) [ libsm ]
      ++ lib.optionals (freetype != null) [ freetype ]
      ++ lib.optionals (fontconfig != null) [ fontconfig ]
    );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "swi-prolog";
  version = "11.0.2";

  src = fetchFromGitHub {
    owner = "SWI-Prolog";
    repo = "swipl";
    tag = "V${finalAttrs.version}";
    hash = "sha256-0ly4HSLk0CPJSmGSVg1jkezNbBPV5F9/2XX4jsQdkeI=";
    fetchSubmodules = true;
  };

  postPatch = ''
    echo "user:file_search_path(pack, '$out/lib/swipl/extra-pack')." >> boot/init.pl
  '';

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
  ]
  ++ lib.optionals (ninja != null) [ ninja ];

  buildInputs = [
    zlib
    openssl
    gperftools
    gmp
    libedit
    utf8proc
  ]
  ++ lib.optionals (libarchive != null) [ libarchive ]
  ++ lib.optionals (libxcrypt != null) [ libxcrypt ]
  ++ optionalDependencies;

  hardeningDisable = [ "format" ];

  # doc2tex reads UTF-8 manual sources; fails with "Illegal multibyte Sequence" under the C locale
  env.LANG = "C.UTF-8";

  cmakeEntries = {
    SWIPL_INSTALL_IN_LIB = true;
  };

  cmakeFlags = lib.optionals (!withNativeCompiler) [
    "-DSWIPL_CC=gcc"
    "-DSWIPL_CXX=g++"
  ];

  preInstall = ''
    mkdir -p $out/lib/swipl/extra-pack
  '';

  postInstall = builtins.concatStringsSep "\n" (map (packInstall "$out") extraPacks);

  # Odd minor versions (e.g. 11.1.x) are the development series; only track even-minor stable releases
  passthru.ekapkgs-update.version-regex = "^V([0-9]+\\.[0-9]*[02468]\\.[0-9]+)$";

  meta = {
    homepage = "https://www.swi-prolog.org";
    description = "Prolog compiler and interpreter";
    license = lib.licenses.bsd2;
    mainProgram = "swipl";
    platforms = lib.platforms.linux;
  };
})
