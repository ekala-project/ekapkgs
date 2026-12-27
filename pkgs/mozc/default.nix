{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  pkg-config,
  gettext,
  python3,
  abseil-cpp,
  protobuf,
  fcitx5,
  qt6,
  xdg-utils,
}:
let
  # Match the submodule revisions in fcitx/mozc-cmake.
  mozcSrc = fetchFromGitHub {
    owner = "fcitx";
    repo = "mozc";
    rev = "3f8dea4bdf72c6af200ecdbe3d456871fb1d5e03";
    hash = "sha256-xiEhdCnXY4NLiQKffTbbArvhUcfpm0tZ9u+A1Bk1t0w=";
  };
  zipcode = fetchFromGitHub {
    owner = "hiroyuki-komatsu";
    repo = "japanpost_zipcode";
    rev = "ba167e0bd99ee9705e40a747c7358f425511f78a";
    hash = "sha256-uM7V9uRYPHftEmcamrp+h78bNtsRB57HJeyQhN45F4g=";
  };
  # Mozc's src/MODULE.bazel pins this separately. Its absence only
  # triggers a warning and silently removes usage examples.
  usageDict = fetchFromGitHub {
    owner = "hiroyuki-komatsu";
    repo = "japanese-usage-dictionary";
    tag = "2025-01-25";
    hash = "sha256-NoLUmkpoS1Bn+2AAcVi9gHMj861+MHPWSQoVGBRtfyQ=";
  };
in
stdenv.mkDerivation {
  pname = "mozc-server";
  version = "3.34.6239";

  src = fetchFromGitHub {
    owner = "fcitx";
    repo = "mozc-cmake";
    rev = "35b68cf9c84588590739bca7bbe8ffe24833ef79";
    hash = "sha256-rmjd4gTLaqzAlZ6WNMsYDefYM3jv+70dTXhbyqdS3x4=";
  };

  outputs = [
    "out"
    "addon"
  ];

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    ninja
    ninja.setupHook
    gettext
    pkg-config
    python3
    protobuf
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    abseil-cpp
    fcitx5
    protobuf
    qt6.qtbase
  ];

  postUnpack = ''
    cp -R ${mozcSrc}/. "$sourceRoot/mozc/"
    chmod -R u+w "$sourceRoot/mozc"
    cp -R ${zipcode}/. "$sourceRoot/japanpost_zipcode/"
    mkdir -p "$sourceRoot/mozc/src/third_party"
    ln -s ${usageDict} "$sourceRoot/mozc/src/third_party/japanese_usage_dictionary"
  '';

  patches = [
    # abseil-cpp 202508 lacks StringResizeAndOverwrite.
    ./abseil-202508.patch
    # List the usage dictionary as input to avoid regenerating it at install.
    ./usage-data-inputs.patch
  ];

  postPatch = ''
    substituteInPlace mozc/src/base/system_util.cc \
      --replace-fail "/usr/lib/mozc" "$out/lib/mozc"
    substituteInPlace mozc/src/base/process.cc \
      --replace-fail "/usr/bin/xdg-open" "${xdg-utils}/bin/xdg-open"
  '';

  # The dictionary generators create a temporary Mozc user profile.
  preBuild = ''
    export XDG_CONFIG_HOME="$TMPDIR"
  '';

  postBuild = ''
    test -s data_manager/oss/usage_item_array.data
  '';

  postInstall = ''
    install -m444 ../mozc/scripts/icons/ui-alpha_half.png \
      "$out/share/icons/hicolor/48x48/apps/org.fcitx.Fcitx5.fcitx_mozc_alpha_half.png"
    moveToOutput lib/fcitx5 "$addon"
    # The plugin locates translations relative to the server directory.
    moveToOutput share/fcitx5 "$addon"
    moveToOutput share/icons "$addon"
    moveToOutput share/metainfo "$addon"
    install -Dm444 ../mozc/LICENSE "$out/share/licenses/mozc/LICENSE"
    install -Dm444 ${usageDict}/LICENSE "$out/share/licenses/mozc/usage-dictionary"
  '';

  dontWrapQtApps = true;

  preFixup = ''
    wrapQtApp "$out/lib/mozc/mozc_tool"
  '';

  # The CMake project pins a specific Mozc commit and has no release tags.
  passthru.ekapkgs-update.skip = true;

  meta = {
    description = "Japanese input method server and configuration tool";
    homepage = "https://github.com/google/mozc";
    license = with lib.licenses; [
      bsd3
      lgpl2Plus
      naist-2003
      publicDomain
      unicode-30
    ];
    platforms = lib.platforms.linux;
  };
}
