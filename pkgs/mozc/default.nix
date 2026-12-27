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
  # Use the Fcitx fork with matching server and input method sources.
  mozcSrc = fetchFromGitHub {
    owner = "fcitx";
    repo = "mozc";
    rev = "a74b67127d710da4dc6fdbbd17320d04741174de";
    hash = "sha256-ITFhc3IetbFWThMoidIDvMWl2gCxiWVyVwxbLCQBSDI=";
  };
  # Use the postal data revisions in src/MODULE.bazel.
  zipcode = fetchFromGitHub {
    owner = "hiroyuki-komatsu";
    repo = "japanpost_zipcode";
    rev = "621d059fbcbfae17bfca15b439692bae934268c3";
    hash = "sha256-8MTeeceGLKtBTcxCOaBku7BCQuOlSMsSZeGdkezGStw=";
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
  version = "3.35.6354";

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
    (python3.withPackages (ps: [ ps.absl-py ]))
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

  patchFlags = [
    "-p1"
    "-l"
  ];

  patches = [
    ./source-layout.patch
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
    test -s data_manager/oss/pos_id_map.data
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

  # Update the untagged CMake adapter, Fcitx sources and dictionaries together.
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
