{
  stdenvNoCC,
  lib,
  fetchFromGitHub,
  makeBinaryWrapper,
  makeDesktopItem,
  java,
  gradle,
  which,
  copyDesktopItems,
  fetchpatch,
}:

let
  javaRuntime = java.v17;
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "freeplane";
  version = "1.13.2";

  src = fetchFromGitHub {
    owner = "freeplane";
    repo = "freeplane";
    tag = "release-${finalAttrs.version}";
    hash = "sha256-NDji6psNXESAY5NWI/Ms63MTgbxZHiIxYAgOSkWHuK0=";
  };

  patches = [
    # Gradle 9.5 compatibility. Remove on next version bump.
    (fetchpatch {
      url = "https://github.com/freeplane/freeplane/commit/34189b58bbdf0027185a212e2d6bd9e289782ef2.patch";
      hash = "sha256-gVCKXme+pB7PV0yBoDMPg6ltCaTGYh1lspEKgwVkDgc=";
    })
  ];

  nativeBuildInputs = [
    makeBinaryWrapper
    java
    gradle.v9
    gradle.v9.setupHook
    copyDesktopItems
  ];

  mitmCache = gradle.v9.fetchDeps {
    inherit (finalAttrs) pname;
    data = ./deps.json;
  };

  gradleFlags = [
    "-Dorg.gradle.javaRuntime.home=${javaRuntime}"
    "-x"
    "test"
  ];

  # share/freeplane/core/org.freeplane.core/META-INF doesn't
  # always get generated with parallel building enabled
  enableParallelBuilding = false;

  preBuild = "mkdir -p freeplane/build";

  gradleBuildTask = "build";

  # Gradle setup hook's dynamic phase assignments don't work with
  # structuredAttrs; prevent auto-registration and call explicitly.
  dontUseGradleConfigure = true;

  configurePhase = ''
    runHook preConfigure
    gradleConfigureHook
    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild
    gradleBuildPhase
    runHook postBuild
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "freeplane";
      desktopName = "freeplane";
      genericName = "Mind-mapper";
      exec = "freeplane";
      icon = "freeplane";
      comment = finalAttrs.meta.description;
      mimeTypes = [
        "application/x-freemind"
        "application/x-freeplane"
        "text/x-troff-mm"
      ];
      categories = [
        "2DGraphics"
        "Chart"
        "Graphics"
        "Office"
      ];
    })
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/share
    cp -a ./BIN/. $out/share/freeplane

    makeWrapper $out/share/freeplane/freeplane.sh $out/bin/freeplane \
      --set FREEPLANE_BASE_DIR $out/share/freeplane \
      --set JAVA_HOME ${javaRuntime} \
      --prefix PATH : ${
        lib.makeBinPath [
          java
          which
        ]
      } \
      --prefix _JAVA_AWT_WM_NONREPARENTING : 1 \
      --prefix _JAVA_OPTIONS " " "-Dawt.useSystemAAFontSettings=gasp"

    runHook postInstall
  '';

  # Upstream also tags `-preNN` prereleases and respins like `release-1.13.5-fix-signatures`
  passthru.ekapkgs-update.version-regex = "^release-([0-9]+\\.[0-9]+\\.[0-9]+)$";

  meta = {
    description = "Mind-mapping software";
    homepage = "https://freeplane.org/";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    mainProgram = "freeplane";
  };
})
