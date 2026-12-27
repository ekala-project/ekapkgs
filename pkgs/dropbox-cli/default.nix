{
  lib,
  stdenvNoCC,
  fetchurl,
  python3,
  dropbox,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "dropbox-cli";
  version = "2026.09.28";

  src = fetchurl {
    url = "https://linux.dropbox.com/packages/nautilus-dropbox-${finalAttrs.version}.tar.bz2";
    hash = "sha256-o9xNUHAn9kH5FZA+pKpvbWYUrvggnFUYlw+EIcej8SM=";
  };

  nativeBuildInputs = [
    python3
    python3.pkgs.docutils
  ];

  buildInputs = [ python3 ];

  dontConfigure = true;

  # The daemon and its desktop file are supplied by the separate dropbox package.
  # Never download a second daemon into the user's home on update or start -i.
  postPatch = ''
    substituteInPlace dropbox.in \
      --replace-fail 'DROPBOX_DIST_PATH = "%s/.dropbox-dist" % PARENT_DIR' 'DROPBOX_DIST_PATH = "${dropbox}/lib/dropbox"' \
      --replace-fail 'os.path.join(DROPBOX_DIST_PATH, "dropboxd")' '"${lib.getExe dropbox}"' \
      --replace-fail '    download()' '    return "Update the Dropbox daemon with your package manager."'
  '';

  # Build only the upstream CLI and its manual, without the Nautilus plugin.
  buildPhase = ''
    runHook preBuild

    python3 build_dropbox.py "$version" "$out/share/dropbox-cli" < dropbox.in > dropbox
    python3 docgen.py "$version" < dropbox.txt.in > dropbox.txt
    rst2man dropbox.txt > dropbox.1

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 dropbox $out/bin/dropbox-cli
    ln -s dropbox-cli $out/bin/dropbox
    install -Dm644 dropbox.1 $out/share/man/man1/dropbox.1

    # With only this package on PATH, "dropbox" invokes the CLI. Have
    # autostart use the command that launches the packaged daemon in both cases.
    mkdir -p "$out/share/dropbox-cli"
    substitute ${dropbox}/share/applications/dropbox.desktop "$out/share/dropbox-cli/dropbox.desktop" \
      --replace-fail "Exec=dropbox" "Exec=dropbox-cli start"

    runHook postInstall
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  versionCheckProgramArg = "version";

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "Command-line client for managing the Dropbox sync daemon";
    homepage = "https://linux.dropbox.com/";
    license = lib.licenses.gpl3Plus;
    platforms = dropbox.meta.platforms;
    mainProgram = "dropbox-cli";
    # Prefer the daemon for bin/dropbox when both packages are installed.
    priority = 10;
  };
})
