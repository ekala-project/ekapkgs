{
  lib,
  stdenv,
  fetchFromGitLab,
  writeText,
  replaceVars,
  meson,
  pkg-config,
  ninja,
  docbook-xsl-nons,
  gettext,
  libxslt,
  gtk3,
  libdrm,
  libevdev,
  libpng,
  libxkbcommon,
  pango,
  systemd,
  xkeyboard-config,
  bashNonInteractive,
  fontconfig,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "plymouth";
  version = "26.134.222";

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitLab {
    domain = "gitlab.freedesktop.org";
    owner = "plymouth";
    repo = "plymouth";
    tag = finalAttrs.version;
    hash = "sha256-TarN9NLWzYmE9GS/rtaa0w8SVOES86sUMZWbnsgRDHY=";
  };

  patches = [
    ./dont-create-broken-symlink.patch
    ./add-runtime-plugin-path.patch
    (replaceVars ./fix-paths.patch {
      fcmatch = "${fontconfig}/bin/fc-match";
    })
  ];

  strictDeps = true;

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    pkg-config
    ninja
    docbook-xsl-nons
    gettext
    libxslt
  ];

  buildInputs = [
    gtk3
    libdrm
    libevdev
    libpng
    libxkbcommon
    pango
    systemd
    xkeyboard-config
    bashNonInteractive
  ];

  mesonEntries = {
    logo = "/etc/plymouth/logo.png";
    background-color = "0x000000";
    background-start-color-stop = "0x000000";
    background-end-color-stop = "0x000000";
    release-file = "/etc/os-release";
    runstatedir = "/run";
    runtime-plugins = true;
    systemd-integration = true;
  };

  mesonFeatures.udev = true;

  mesonFlags =
    let
      crossFile = writeText "cross-file.conf" ''
        [binaries]
        systemd-tty-ask-password-agent = '${lib.getBin systemd}/bin/systemd-tty-ask-password-agent'
      '';
    in
    [
      "--sysconfdir=/etc"
      "--localstatedir=/var"
      "--cross-file=${crossFile}"
    ];

  postPatch = ''
    substituteInPlace meson.build \
      --replace-fail "run_command(['scripts/generate-version.sh'], check: true).stdout().strip()" "'${finalAttrs.version}'"

    # prevent installing unused non-$out dirs to DESTDIR
    sed -i '/^install_emptydir/d' src/meson.build
  '';

  postInstall = ''
    # Move stuff from DESTDIR to proper location.
    cp -a "$DESTDIR/etc" "$out"
    rm -r "$DESTDIR/etc"
    for o in $(getAllOutputNames); do
        if [[ "$o" = "debug" ]]; then continue; fi
        cp -a "$DESTDIR/''${!o}" "$(dirname "''${!o}")"
        rm -r "$DESTDIR/''${!o}"
    done
    # Ensure the DESTDIR is removed.
    rmdir "$DESTDIR/${builtins.storeDir}" "$DESTDIR/${builtins.dirOf builtins.storeDir}" "$DESTDIR"
  '';

  env.DESTDIR = "${placeholder "out"}/dest";

  meta = {
    homepage = "https://www.freedesktop.org/wiki/Software/Plymouth/";
    description = "Boot splash and boot logger";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
  };
})
