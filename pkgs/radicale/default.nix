{
  fetchFromGitHub,
  lib,
  openssl,
  python3,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "radicale";
  version = "3.9.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Kozea";
    repo = "Radicale";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wqnumb/i25CWFYi2LA7YE2phosOzESHzZge7+RAQk84=";
  };

  build-system = with python3.pkgs; [
    setuptools
  ];

  dependencies =
    with python3.pkgs;
    [
      defusedxml
      libpass
      vobject
      pika
      requests
      ldap3
      python-pam
    ]
    ++ libpass.optional-dependencies.argon2
    ++ libpass.optional-dependencies.bcrypt;

  # upstream switched the dist name back to passlib; libpass ships the same
  # `passlib` module but its metadata name is still libpass
  pythonRemoveDeps = [ "passlib" ];

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    # test_client_certificate_and_handshake_failure generates certificates
    openssl
  ]
  ++ (with python3.pkgs; [
    pytestCheckHook
    waitress
  ]);

  # skip tests which try to measure how long something takes; makes the build fail sometimes
  disabledTests = [ "delay" ];

  passthru.tests = {
    # inherit (nixosTests) radicale;
  };

  meta = {
    homepage = "https://radicale.org/v3.html";
    changelog = "https://github.com/Kozea/Radicale/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    description = "CalDAV and CardDAV server";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.unix;
  };
})
