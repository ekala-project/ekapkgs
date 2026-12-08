{
  lib,
  stdenv,
  python3Packages,
  fetchPypi,
  file,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "sqlmap";
  version = "1.10.12";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-5az76in2w19MK1IL/KW2WZuweDylN1raQNqgcT77EZ8=";
  };

  postPatch = ''
    substituteInPlace sqlmap/thirdparty/magic/magic.py --replace "ctypes.util.find_library('magic')" \
      "'${file}/lib/libmagic${stdenv.hostPlatform.extensions.sharedLibrary}'"

    # the check for the last update date does not work in Nix,
    # since the timestamp of the all files in the nix store is reset to the unix epoch
    echo 'LAST_UPDATE_NAGGING_DAYS = float("inf")' >> sqlmap/lib/core/settings.py
  '';

  build-system = with python3Packages; [ setuptools ];

  # No tests in archive

  pythonImportsCheck = [ "sqlmap" ];

  meta = {
    description = "Automatic SQL injection and database takeover tool";
    homepage = "https://sqlmap.org";
    changelog = "https://github.com/sqlmapproject/sqlmap/releases/tag/${finalAttrs.version}";
    license = lib.licenses.gpl2Plus;
    mainProgram = "sqlmap";
    platforms = lib.platforms.unix;
  };
})
