{
  lib,
  stdenv,
  autoPatchelfHook,
  fetchFromGitHub,
  buildNpmPackage,
  desktop-file-utils,
  electron_44,
}:

let
  version = "2.5.0";
in
buildNpmPackage {
  pname = "notion-electron";
  inherit version;

  src = fetchFromGitHub {
    owner = "anechunaev";
    repo = "notion-electron";
    tag = "v${version}";
    hash = "sha256-hgEseSpGoGiqpCHEiIPzEZPkCpk/iQi3vPySnkdSrwA=";
  };

  npmDepsHash = "sha256-7h/aKuMinm5VjGOHX8gStPc/IsOpWm5TEg/3c1l7M18=";
  npmFlags = [ "--ignore-scripts" ];

  nativeBuildInputs = [
    desktop-file-utils
    autoPatchelfHook
  ];
  buildInputs = [ stdenv.cc.cc.lib ];

  installPhase = ''
    runHook preInstall

    npm prune --offline --omit=dev --no-save --ignore-scripts
    app="$out/lib/notion-electron"
    mkdir -p "$app"
    # npm also installs musl builds, which cannot be loaded by this Electron.
    rm -r node_modules/@img/*-linuxmusl-*
    cp -r package.json out assets node_modules "$app/"
    install -Dm644 assets/icons/desktop.png "$out/share/icons/hicolor/256x256/apps/notion-electron.png"
    desktop-file-install --dir="$out/share/applications" \
      --set-key=Exec --set-value="notion-electron %U" notion-electron.desktop

    makeWrapper ${electron_44}/bin/electron "$out/bin/notion-electron" \
      --add-flags "$app" \
      --add-flags "--disable-update-functionality"

    runHook postInstall
  '';

  meta = {
    description = "Unofficial Notion desktop client for Linux";
    homepage = "https://github.com/anechunaev/notion-electron";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "notion-electron";
  };
}
