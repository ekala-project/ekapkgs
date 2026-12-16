{
  lib,
  python3Packages,
  fetchPypi,
  librsync,
}:

let
  pypkgs = python3Packages;

in
pypkgs.buildPythonApplication (finalAttrs: {
  pname = "rdiff-backup";
  version = "2.2.7";
  pyproject = true;

  src = fetchPypi {
    pname = "rdiff_backup";
    inherit (finalAttrs) version;
    hash = "sha256-qIoeuJXzxsfcwS2JerU+MB+fScmsYbBQOb4hKJHH1dc=";
  };

  build-system = with pypkgs; [
    setuptools
    setuptools-scm
  ];

  buildInputs = [ librsync ];

  dependencies = with pypkgs; [ pyyaml ];

  # no tests from pypi

  pythonImportsCheck = [ "rdiff_backup" ];

  meta = {
    description = "Backup system trying to combine best a mirror and an incremental backup system";
    homepage = "https://rdiff-backup.net";
    license = lib.licenses.gpl2Only;
    mainProgram = "rdiff-backup";
    platforms = lib.platforms.all;
  };
})
