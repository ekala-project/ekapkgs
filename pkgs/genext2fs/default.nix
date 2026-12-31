{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  libarchive,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "genext2fs";
  version = "1.7.6";

  src = fetchFromGitHub {
    owner = "bestouff";
    repo = "genext2fs";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-FO8U58PKHrJLeIoskUEfvC9h2o7IKhnXSARUn6LMrqA=";
  };

  nativeBuildInputs = [ autoreconfHook ];

  buildInputs = [
    libarchive
  ];

  configureFlags = [
    "--enable-libarchive"
  ];

  meta = {
    homepage = "https://github.com/bestouff/genext2fs";
    description = "Tool to generate ext2 filesystem images without requiring root privileges";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.all;
    mainProgram = "genext2fs";
  };
})
