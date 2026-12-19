{
  lib,
  python3Packages,
  fetchPypi,
}:

python3Packages.buildPythonPackage (finalAttrs: {
  pname = "ansible";
  version = "15.1.0";
  pyproject = true;

  src = fetchPypi {
    pname = "ansible";
    inherit (finalAttrs) version;
    hash = "sha256-F9YIttTm9kJfDNH1PdBV/STy6lko5AXPMtz0uSKQL78=";
  };

  # we make ansible-core depend on ansible, not the other way around,
  # since when you install ansible-core you will not have ansible
  # executables installed in the PATH variable
  pythonRemoveDeps = [ "ansible-core" ];

  build-system = with python3Packages; [ setuptools ];

  dependencies = with python3Packages; [
    # ansible.netcommon
    passlib
    jxmlease
    ncclient
    netaddr
    paramiko
    ansible-pylibssh
    xmltodict
    # ansible.utils
    jsonschema
    textfsm
    # ttp - omitted due to broken aiohttp transitive dependency (pkgconfig setup-hook bug)
    # community.general
    jmespath
  ];

  # don't try and fail to strip 48000+ non strippable files, it takes >5 minutes!
  dontStrip = true;

  # difficult to test

  meta = {
    description = "Radically simple IT automation";
    mainProgram = "ansible-community";
    homepage = "https://www.ansible.com";
    changelog = "https://github.com/ansible-community/ansible-build-data/blob/${finalAttrs.version}/${lib.versions.major finalAttrs.version}/CHANGELOG-v${lib.versions.major finalAttrs.version}.rst";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.unix;
  };
})
