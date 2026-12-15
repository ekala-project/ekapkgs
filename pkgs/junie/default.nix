{
  lib,
  stdenv,
  fetchurl,
  unzip,
  makeWrapper,
  autoPatchelfHook,
  alsa-lib,
  freetype,
  giflib,
  harfbuzz,
  lcms2,
  libjpeg,
  libpng,
  libx11,
  libxext,
  libxi,
  libxrender,
  libxtst,
  pcsclite,
  wayland,
  zlib,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

let
  version = "4289.3";

  platformMap = {
    x86_64-linux = "linux-amd64";
    aarch64-linux = "linux-aarch64";
    aarch64-darwin = "macos-aarch64";
  };

  system = stdenv.hostPlatform.system;
  platform = platformMap.${system} or (throw "junie: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-AYuNQC1/1jhSykIoEzxJKcF19OV3zp9cTVI5msycmms=";
    aarch64-linux = "sha256-QmJTwdRyEcS6Nexj5FoZ3mIRTAERozqRElD8+CxDhGM=";
    aarch64-darwin = "sha256-Y9Glco0uEbhadpEfjrdG2sqrvFFsPy9aHU4CrqpDSAY=";
  };
in
stdenv.mkDerivation {
  pname = "junie";
  inherit version;

  src = fetchurl {
    url = "https://github.com/JetBrains/junie/releases/download/${version}/junie-release-${version}-${platform}.zip";
    hash = hashes.${system};
  };

  nativeBuildInputs = [
    unzip
    makeWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    freetype
    giflib
    harfbuzz
    lcms2
    libjpeg
    libpng
    libx11
    libxext
    libxi
    libxrender
    libxtst
    pcsclite
    stdenv.cc.cc.lib
    wayland
    zlib
  ];

  sourceRoot = ".";

  # Don't strip: the bundled JRE's jimage (lib/modules) gets corrupted.
  dontStrip = true;

  installPhase = ''
    mkdir -p $out/bin
  ''
  + (
    if stdenv.hostPlatform.isDarwin then
      ''
        mkdir -p $out/Applications
        cp -R Applications/junie.app $out/Applications/
        makeWrapper $out/Applications/junie.app/Contents/MacOS/junie $out/bin/junie
      ''
    else
      # Linux archive is a plain jpackage app-image: junie-app/{bin,lib}.
      ''
        mkdir -p $out/opt
        cp -r junie-app $out/opt/junie
        ln -s $out/opt/junie/bin/junie $out/bin/junie
      ''
  );

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  versionCheckProgramArg = "--version";

  # OpenJDK resolves user.home via getpwuid() and ignores $HOME; in the Nix
  # sandbox that path is unusable, so point it at a scratch dir.
  versionCheckKeepEnvironment = [ "JAVA_TOOL_OPTIONS" ];

  preVersionCheck = ''
    export JAVA_TOOL_OPTIONS="-Duser.home=$(mktemp -d)"
  '';

  # GitHub releases interleave nightly builds (junie-nightly-*.zip) with
  # releases under the same numeric tag scheme. Nightlies are always tagged
  # <build>.1 while release builds are respins (<build>.3 and up), so skip .1.
  passthru.ekapkgs-update.version-regex = "^([0-9]+\\.(?:[2-9]|[1-9][0-9]+))$";

  meta = {
    description = "Junie, JetBrains AI coding agent CLI";
    homepage = "https://github.com/JetBrains/junie";
    changelog = "https://github.com/JetBrains/junie/releases/tag/${version}";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    mainProgram = "junie";
  };
}
