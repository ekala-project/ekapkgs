{
  stdenv,
  lib,
  fetchFromGitHub,
  gettext,
  ncurses,
  asciidoc,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "yash";
  version = "2.62";

  src = fetchFromGitHub {
    owner = "magicant";
    repo = "yash";
    tag = finalAttrs.version;
    hash = "sha256-cEUhApBCRMltysOQnvAQ57Z3aIs8yxg3X4bbQUw+KIk=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    asciidoc
    gettext
  ];

  buildInputs = [ ncurses ] ++ lib.optionals stdenv.hostPlatform.isDarwin [ gettext ];

  passthru.shellPath = "/bin/yash";

  meta = {
    homepage = "https://yash.osdn.jp/index.html.en";
    description = "Yet another POSIX-compliant shell";
    mainProgram = "yash";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.all;
  };
})
