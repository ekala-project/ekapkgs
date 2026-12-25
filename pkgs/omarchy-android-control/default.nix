{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  fetchurl,
  callPackage,
  java,
  unzip,
}:

let
  # Match bin/fetch-sdk. Only the Java libraries are needed, even on ARM.
  platform = fetchurl {
    url = "https://dl.google.com/android/repository/platform-35_r02.zip";
    hash = "sha256-CYjKytAbOKGKR7rBSgaV8ka8dsGwbA7rjrDcglqwyOA=";
  };

  buildTools = fetchurl {
    url = "https://dl.google.com/android/repository/build-tools_r35_linux.zip";
    hash = "sha256-vTpJZpEuuLMO0NALDNprZUO5SdX/4AvqVMBMgeFWHYg=";
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "omarchy-android-control";
  version = "0-unstable-2026-12-14";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "omarchy-android-control";
    rev = "2ba3aacf132b0e6f411165a940f21a2ba997d45a";
    hash = "sha256-q+E8827hVbq5gqLyp3ybBeMpC2qawBbjVi4Iqp530uI=";
  };

  nativeBuildInputs = [
    java.v17
    unzip
  ];

  buildPhase = ''
    unzip -p ${platform} android-35/android.jar > android.jar
    unzip -p ${buildTools} android-15/lib/d8.jar > d8.jar
    # The upstream build also checks the DEX header and server class.
    bash bin/build android.jar d8.jar
  '';

  installPhase = ''
    install -Dm644 build/omarchy-android-control.dex -t "$out/share/omarchy-android-control"
    install -Dm644 LICENSE -t "$out/share/licenses/omarchy-android-control"
  '';

  passthru.tests.smoke = callPackage ./smoke-test.nix {
    omarchy-android-control = finalAttrs.finalPackage;
  };

  meta = {
    description = "Android server for the Omarchy Phone client";
    homepage = "https://github.com/omacom/omarchy-android-control";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
})
