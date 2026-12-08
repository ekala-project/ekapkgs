{
  lib,
  python3,
  fetchFromGitHub,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "getmail6";
  version = "6.21.03";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "getmail6";
    repo = "getmail6";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EmHNJ0dVL11AurXhAAChNqiOvcz4qxG779so4ijuQmk=";
  };

  build-system = with python3.pkgs; [
    setuptools
  ];

  # needs a Docker setup

  pythonImportsCheck = [ "getmailcore" ];

  postPatch = ''
    # getmail spends a lot of effort to build an absolute path for
    # documentation installation; too bad it is counterproductive now
    sed -e '/datadir or prefix,/d' -i setup.py
    sed -e 's,/usr/bin/getmail,$(dirname $0)/getmail,' -i getmails
  '';

  meta = {
    description = "Program for retrieving mail";
    homepage = "https://getmail6.org";
    changelog = "https://github.com/getmail6/getmail6/blob/${finalAttrs.src.tag}/docs/CHANGELOG";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.unix;
  };
})
