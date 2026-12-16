{
  lib,
  cloud-utils,
  meson,
  ninja,
  pkg-config,
  dmidecode,
  fetchFromGitHub,
  iproute2,
  openssh,
  python3,
  shadow,
  systemd,
  coreutils,
  busybox,
  procps,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "cloud-init";
  version = "26.2";
  # Built with meson since 25.3
  pyproject = false;

  namePrefix = "";

  src = fetchFromGitHub {
    owner = "canonical";
    repo = "cloud-init";
    tag = finalAttrs.version;
    hash = "sha256-OFgn1zOoWivNB5JPszFjhSzmILDRJ9aR9A9y81oBwMk=";
  };

  patches = [
    ./0001-add-nixos-support.patch
  ];

  postPatch = ''
    substituteInPlace cloudinit/net/networkd.py \
      --replace-fail '["/usr/sbin", "/bin"]' '["/usr/sbin", "/bin", "${iproute2}/bin", "${systemd}/bin"]'

    # sysconfdir is relative to the prefix, not to DESTDIR
    substituteInPlace meson.build \
      --replace-fail "'mkdir -p \''${DESTDIR}/'" "'mkdir -p \''${MESON_INSTALL_DESTDIR_PREFIX}/'"

    patchShebangs tools/render-template
  '';

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    ninja
    pkg-config
  ];

  buildInputs = [ systemd ];

  mesonEntries = {
    init_system = "systemd";
    bash_completion = false;
    # Install the python modules under $out instead of python's own prefix
    "python.install_env" = "prefix";
  };

  env = {
    PKG_CONFIG_SYSTEMD_SYSTEMDSYSTEMUNITDIR = "${placeholder "out"}/lib/systemd/system";
    PKG_CONFIG_SYSTEMD_SYSTEMDSYSTEMGENERATORDIR = "${placeholder "out"}/lib/systemd/system-generators";
    PKG_CONFIG_UDEV_UDEVDIR = "${placeholder "out"}/lib/udev";
  };

  postInstall = ''
    wrapProgram $out/libexec/cloud-init/write-ssh-key-fingerprints \
      --prefix PATH : "${lib.makeBinPath [ openssh ]}"
  '';

  propagatedBuildInputs = with python3.pkgs; [
    configobj
    jinja2
    jsonpatch
    jsonschema
    netifaces
    oauthlib
    pyserial
    pyyaml
    requests
  ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [
      dmidecode
      cloud-utils.guest
      busybox
    ])
  ];

  pythonImportsCheck = [
    "cloudinit"
  ];

  # Upstream also pushes ubuntu/X-0ubuntuN packaging tags; only track release tags
  passthru.ekapkgs-update.version-regex = "^([0-9]+\\.[0-9]+(?:\\.[0-9]+)?)$";

  meta = {
    homepage = "https://github.com/canonical/cloud-init";
    description = "Provides configuration and customization of cloud instance";
    changelog = "https://github.com/canonical/cloud-init/raw/${finalAttrs.version}/ChangeLog";
    license = with lib.licenses; [
      asl20
      gpl3Plus
    ];
    platforms = lib.platforms.linux;
  };
})
