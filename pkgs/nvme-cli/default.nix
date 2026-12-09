{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  meson,
  ninja,
  json_c,
  keyutils,
  kmod,
  libarchive,
  openssl,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nvme-cli";
  version = "3.3";

  src = fetchFromGitHub {
    owner = "linux-nvme";
    repo = "nvme-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qnDIp3XQ+nDd8G9fbaVAGRcqZPtnrGgjpim++ILBNiY=";
  };

  # libkmod and libarchive are dlopen()ed at runtime by soname
  postPatch = ''
    substituteInPlace meson.build \
      --replace-fail "'libkmod.so.2'" "'${lib.getLib kmod}/lib/libkmod.so.2'" \
      --replace-fail "'libarchive.so.13'" "'${lib.getLib libarchive}/lib/libarchive.so.13'"
  '';

  mesonEntries = {
    version-tag = finalAttrs.version;
    tests = false;
    examples = false;
  };

  mesonFeatures = {
    # Python bindings for the bundled libnvme
    python = false;
    # Technology preview daemons that require libsystemd
    nvme-discoverd = false;
    nvme-keysd = false;
    mdns = false;
    kmip = false;
  };

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    ninja
    pkg-config
  ];

  buildInputs = [
    json_c
    keyutils
    kmod
    libarchive
    openssl
    zlib
  ];

  meta = {
    description = "NVM-Express user space tooling for Linux";
    longDescription = ''
      NVM-Express is a fast, scalable host controller interface designed to
      address the needs for not only PCI Express based solid state drives, but
      also NVMe-oF(over fabrics).
      This nvme program is a user space utility to provide standards compliant
      tooling for NVM-Express drives. It was made specifically for Linux as it
      relies on the IOCTLs defined by the mainline kernel driver.
    '';
    homepage = "https://github.com/linux-nvme/nvme-cli";
    changelog = "https://github.com/linux-nvme/nvme-cli/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    mainProgram = "nvme";
  };
})
