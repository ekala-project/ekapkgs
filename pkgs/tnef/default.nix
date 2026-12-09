{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "tnef";
  version = "1.5.0";

  src = fetchFromGitHub {
    owner = "verdammelt";
    repo = "tnef";
    tag = finalAttrs.version;
    hash = "sha256-VqFBzokavpdMgeTDTybuPs2V1fLuALq5iaIf4+W2CIQ=";
  };

  doCheck = true;
  # tests/cmdline/*.test all extract and remove the same AUTHORS file in
  # srcdir, so they race when run in parallel
  enableParallelChecking = false;

  nativeBuildInputs = [ autoreconfHook ];

  meta = {
    description = "Unpacks MIME attachments of type application/ms-tnef";
    homepage = "https://github.com/verdammelt/tnef";
    license = lib.licenses.gpl2;
    platforms = lib.platforms.all;
    mainProgram = "tnef";
  };
})
