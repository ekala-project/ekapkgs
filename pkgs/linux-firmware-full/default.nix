{
  lib,
  stdenvNoCC,
  fetchFromGitLab,
  python3,
  rdfind,
  which,
  writeShellScriptBin,
}:

let
  # check-whence.py asks git for the file list. Release archives have no
  # .git directory, so enumerate the pristine tree before installation.
  listFiles = writeShellScriptBin "git" ''
    if [ "$#" != 1 ] || [ "$1" != ls-files ]; then
      echo "Unexpected git invocation: $*" >&2
      exit 1
    fi
    find -type f -printf '%P\n'
  '';
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "linux-firmware-full";
  version = "20261124";

  src = fetchFromGitLab {
    owner = "kernel-firmware";
    repo = "linux-firmware";
    tag = finalAttrs.version;
    hash = "sha256-7iWet8RejUgm9L2oiZkUiWoW7NvtKZ+fBaVDFgGLcnM=";
  };

  nativeBuildInputs = [
    listFiles
    python3
    rdfind
    which
  ];

  postUnpack = ''
    patchShebangs .
  '';

  installTargets = [
    "install"
    "dedup"
  ];

  makeFlags = [ "DESTDIR=$(out)" ];

  dontFixup = true;

  meta = {
    description = "Complete Linux firmware distribution with upstream aliases";
    homepage = "https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git";
    license = lib.licenses.unfreeRedistributableFirmware;
    platforms = lib.platforms.linux;
    sourceProvenance = [ lib.sourceTypes.binaryFirmware ];
    priority = 6;
  };
})
