{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  gettext,
  extra-cmake-modules,
  libime,
  boost,
  fcitx5,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fcitx5-table-extra";
  version = "5.1.13";

  src = fetchFromGitHub {
    owner = "fcitx";
    repo = "fcitx5-table-extra";
    tag = finalAttrs.version;
    hash = "sha256-xEWLzLzhsK+nuHJ+qDs5AENqMMV2IyyHA/giQTmQgro=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
    gettext
  ];

  buildInputs = [
    boost
    extra-cmake-modules
    libime
    fcitx5
  ];

  meta = {
    description = "Additional Chinese input tables for Fcitx 5";
    homepage = "https://github.com/fcitx/fcitx5-table-extra";
    license = with lib.licenses; [
      gpl3Plus
      publicDomain
    ];
    platforms = lib.platforms.linux;
  };
})
