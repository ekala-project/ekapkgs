{
  cmocka,
  fetchFromGitHub,
  lib,
  libtraceevent,
  meson,
  ninja,
  pciutils,
  pkg-config,
  python3,
  sqlite,
  stdenv,
  enableDmidecode ? stdenv.hostPlatform.isx86_64,
  dmidecode ? null,
}:

let
  pythonEnv = python3.withPackages (ps: [ ps.sqlalchemy ]);
in
stdenv.mkDerivation (finalAttrs: {
  pname = "rasdaemon";
  version = "1.0.1";

  src = fetchFromGitHub {
    owner = "mchehab";
    repo = "rasdaemon";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vRzn7PKmXXHKLpwaqlgwzZ+iE6s3+RacUAhzGFJoLaw=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    ninja
    pkg-config
    pythonEnv
  ];

  buildInputs = [
    libtraceevent
    pciutils
    sqlite
  ];

  # ras-mc-ctl and the other helpers are Python scripts
  propagatedBuildInputs = [ pythonEnv ];

  checkInputs = [ cmocka ];

  postPatch = ''
    patchShebangs contrib/
    substituteInPlace tests/test-db-cli.c \
      --replace-fail "'%s/util/ras-mc-ctl.py'" "python3 '%s/util/ras-mc-ctl.py'"
  ''
  + lib.optionalString (enableDmidecode && dmidecode != null) ''
    substituteInPlace util/ras_dimm.py \
      --replace-fail 'which("dmidecode")' '"${lib.getExe dmidecode}"'
  '';

  mesonFeatures = {
    mysql = false;
    postgresql = false;
  };

  outputs = [
    "out"
    "dev"
    "man"
    "inject"
  ];

  doCheck = true;

  postInstall = ''
    install -Dm 0755 ../contrib/edac-fake-inject $inject/bin/edac-fake-inject
    install -Dm 0755 ../contrib/edac-tests $inject/bin/edac-tests
  '';

  meta = {
    description = ''
      A Reliability, Availability and Serviceability (RAS) logging tool using EDAC kernel tracing events
    '';
    longDescription = ''
      Rasdaemon is a RAS (Reliability, Availability and Serviceability) logging
      tool. It records memory errors, using the EDAC tracing events. EDAC is a
      Linux kernel subsystem with handles detection of ECC errors from memory
      controllers for most chipsets on i386 and x86_64 architectures. EDAC
      drivers for other architectures like arm also exists.
    '';
    homepage = "https://github.com/mchehab/rasdaemon";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    changelog = "${finalAttrs.meta.homepage}/releases/tag/v${finalAttrs.version}";
  };
})
