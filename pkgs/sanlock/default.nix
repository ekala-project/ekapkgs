{
  lib,
  stdenv,
  fetchFromCodeberg,
  pkg-config,
  libuuid,
  libaio,
  python3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sanlock";
  version = "3.9.4";

  src = fetchFromCodeberg {
    owner = "sanlock";
    repo = "sanlock";
    tag = "sanlock-${finalAttrs.version}";
    hash = "sha256-ll7pZFcXO4U3Qz5pUzen5QKPv3Dih/xBPaCj4PT1OLw=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    pkg-config
    python3
  ];

  buildInputs = [
    libuuid
    libaio
  ];

  preBuild = ''
    cd wdmd
  '';

  # The Makefiles hardcode /usr paths via these variables (no prefix support)
  makeFlags = [
    "BINDIR=${placeholder "out"}/bin"
    "LIBDIR=${placeholder "out"}/lib"
    "HEADIR=${placeholder "out"}/include"
    "MANDIR=${placeholder "out"}/share/man"
  ];

  postBuild = ''
    cd ../src
    make "''${makeFlags[@]}"
  '';

  postInstall = ''
    make install "''${makeFlags[@]}"
  '';

  meta = {
    description = "Shared storage lock manager";
    homepage = "https://codeberg.org/sanlock/sanlock";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.linux;
    mainProgram = "sanlock";
  };
})
