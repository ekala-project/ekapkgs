{
  stdenv,
  fetchgit,
  lib,
  meson,
  ninja,
  pkg-config,
  openssl,
  libdrm,
  libevent,
  libyaml,
  libyuv,
  gstreamer,
  python3,
  python3Packages,
  udev,
  libpisp,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libcamera";
  version = "0.8.0";

  src = fetchgit {
    url = "https://git.libcamera.org/libcamera/libcamera.git";
    tag = "v${finalAttrs.version}";
    hash = "sha256-HPQZEzxH1QqmNpMVvKeYl2o7rxfNNP+npCyzYHYyFP8=";
  };

  outputs = [
    "out"
    "dev"
  ];

  strictDeps = true;

  postPatch = ''
    patchShebangs src/py/ utils/

    # Installed Nix libraries retain a RUNPATH, which libcamera treats as a build tree.
    substituteInPlace src/libcamera/source_paths.cpp \
      --replace-fail 'if (ret == 0)' "if (ret == 0 || dirname(info.dli_fname) == \"$out/lib\")"
  '';

  preBuild = ''
    ninja src/ipa-priv-key.pem
    install -D ${./ipa-priv-key.pem} src/ipa-priv-key.pem
  '';

  # The LD cache hook rewrites ELF files at the end of postFixup.
  postPhases = [ "signIpaModules" ];

  signIpaModules = ''
    ../src/ipa/ipa-sign-install.sh src/ipa-priv-key.pem $out/lib/libcamera/ipa/ipa_*.so
  '';

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    ninja
    pkg-config
    python3
    python3Packages.jinja2
    python3Packages.pyyaml
    python3Packages.ply
    openssl
  ];

  buildInputs = [
    openssl
    gstreamer
    gstreamer.plugins-base
    libevent
    libdrm
    udev
    python3Packages.pybind11
    libyaml
    libyuv
  ]
  ++ lib.optionals stdenv.hostPlatform.isAarch [ libpisp ];

  mesonEntries = {
    werror = false;
  };

  mesonAutoFeatures = "disabled";

  mesonFeatures = {
    cam = true;
    cam-output-kms = true;
    gstreamer = true;
    pycamera = true;
    udev = true;
    v4l2 = true;
  };

  env.NIX_CFLAGS_COMPILE = "-Wno-error=deprecated-declarations";

  meta = {
    description = "Open source camera stack and framework for Linux, Android, and ChromeOS";
    homepage = "https://libcamera.org";
    mainProgram = "cam";
    license = lib.licenses.lgpl2Plus;
    platforms = lib.platforms.linux;
  };
})
