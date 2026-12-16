{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  glib,
  gtk3,
  gettext,
  pango,
  libx11,
  makeWrapper,
  pcre2,
  perl,
  pkg-config,
  vte,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sakura";
  version = "3.8.9";

  src = fetchFromGitHub {
    owner = "dabisu";
    repo = "sakura";
    tag = "SAKURA_${lib.replaceStrings [ "." ] [ "_" ] finalAttrs.version}";
    hash = "sha256-rBE7ULlR7rH6L8ISS2o7kMGx1/9wgM/FN7Mcfgj8UpY=";
  };

  # gio-unix-2.0 is looked up, but its include dirs are never added
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'INCLUDE_DIRECTORIES (. ''${GTK_INCLUDE_DIRS}' 'INCLUDE_DIRECTORIES (. ''${GLIB_INCLUDE_DIRS} ''${GTK_INCLUDE_DIRS}'
  '';

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    gettext
    makeWrapper
    perl
    pkg-config
  ];

  buildInputs = [
    glib
    gtk3
    libx11
    pango
    pcre2
    vte
  ];

  strictDeps = true;

  postFixup = ''
    wrapProgram $out/bin/sakura \
      --suffix XDG_DATA_DIRS : ${gtk3}/share/gsettings-schemas/${gtk3.name}/
  '';

  meta = {
    homepage = "https://www.pleyades.net/david/projects/sakura";
    description = "Terminal emulator based on GTK and VTE";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
    mainProgram = "sakura";
  };
})
