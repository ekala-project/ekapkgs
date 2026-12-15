{
  lib,
  stdenv,
  fetchFromGitHub,
  docutils,
  makeWrapper,
  gnupg,
  curl,
  rsync,
  coreutils,
  gawk,
  sed,
  grep,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "git-remote-gcrypt";
  version = "1.5";

  src = fetchFromGitHub {
    owner = "spwhitton";
    repo = "git-remote-gcrypt";
    tag = finalAttrs.version;
    hash = "sha256-uy6s3YQwY/aZmQoW/qe1YrSlfNHyDTXBFxB6fPGiPNQ=";
  };

  outputs = [
    "out"
    "man"
  ];

  nativeBuildInputs = [
    docutils
    makeWrapper
  ];

  installPhase = ''
    prefix="$out" ./install.sh
    wrapProgram "$out/bin/git-remote-gcrypt" \
      --prefix PATH ":" "${
        lib.makeBinPath [
          gnupg
          curl
          rsync
          coreutils
          gawk
          sed
          grep
        ]
      }"
  '';

  # Upstream also tags Debian packaging (debian/<ver>-<rev>); track only plain release tags
  passthru.ekapkgs-update.version-regex = "^([0-9.]+)$";

  meta = {
    homepage = "https://spwhitton.name/tech/code/git-remote-gcrypt";
    description = "Git remote helper for GPG-encrypted remotes";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.unix;
    mainProgram = "git-remote-gcrypt";
  };
})
