{
  stdenv,
  lib,
  fetchzip,
  pkg-config,
  autoreconfHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libpff";
  version = "20261030";

  src = fetchzip {
    url = "https://github.com/libyal/libpff/releases/download/${finalAttrs.version}/libpff-alpha-${finalAttrs.version}.tar.gz";
    hash = "sha256-GFaL20Kj3W0J1B6pjUYRVYXVeOEq9WiPZg3biUkvYA4=";
  };

  nativeBuildInputs = [
    pkg-config
    autoreconfHook
  ];

  outputs = [
    "bin"
    "dev"
    "out"
  ];

  meta = {
    description = "Library and tools to access the Personal Folder File (PFF) and the Offline Folder File (OFF) format";
    homepage = "https://github.com/libyal/libpff";
    downloadPage = "https://github.com/libyal/libpff/releases";
    changelog = "https://github.com/libyal/libpff/blob/${finalAttrs.version}/ChangeLog";
    license = lib.licenses.lgpl3Only;
  };
})
