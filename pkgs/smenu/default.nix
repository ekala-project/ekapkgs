{
  lib,
  stdenv,
  fetchFromGitHub,
  ncurses,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "smenu";
  version = "1.6.0";

  src = fetchFromGitHub {
    owner = "p-gen";
    repo = "smenu";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-b3LJyt8SPd7+a8rtRuVJDRb65rNjzbvynb/Veq9FEQA=";
  };

  buildInputs = [ ncurses ];

  meta = {
    description = "Terminal selection utility";
    homepage = "https://github.com/p-gen/smenu";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.unix;
    mainProgram = "smenu";
  };
})
