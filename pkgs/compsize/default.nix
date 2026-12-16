{
  lib,
  stdenv,
  fetchFromGitHub,
  btrfs-progs,
}:

stdenv.mkDerivation {
  pname = "compsize";
  version = "1.5-unstable-2023-12-24";

  src = fetchFromGitHub {
    owner = "kilobyte";
    repo = "compsize";
    rev = "d79eacf77abe3b799387bb8a4e07a18f1f1031e8";
    sha256 = "sha256-pwHFllwTznhgZAGtGsULoLLBZlCllGt1eBmUKoJ/2wk=";
  };

  patches = [
    ./btrfs-progs-6-10-1.patch
  ];

  strictDeps = true;

  outputs = [
    "out"
    "man"
  ];

  buildInputs = [ btrfs-progs ];

  installFlags = [
    "PREFIX=${placeholder "out"}"
  ];

  # Pinned to an unstable commit after v1.5, the latest release; the only other
  # tags are Debian packaging (`debian/1.5-1`), so there is nothing newer to track
  passthru.ekapkgs-update.skip = true;

  meta = {
    description = "Find compression type/ratio on a file or set of files in the Btrfs filesystem";
    mainProgram = "compsize";
    homepage = "https://github.com/kilobyte/compsize";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
  };
}
