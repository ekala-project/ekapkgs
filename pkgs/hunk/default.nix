{
  lib,
  fetchFromGitHub,
  bun,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

let
  version = "0.27.0";
in
bun.buildPackage {
  pname = "hunk";
  inherit version;

  src = fetchFromGitHub {
    owner = "modem-dev";
    repo = "hunk";
    tag = "v${version}";
    hash = "sha256-tzn+XpHCEm1exnofnBKhAhB/oErrLO+Fs3BChM8roRQ=";
  };

  node_modulesHash = "sha256-GbBFWZB1/wUsTs1XfSsjKB1r5lO9wleQVACph28b3OY=";

  bunBuildCommand = ''
    bun build --compile --no-compile-autoload-bunfig \
      ./packages/hunk/src/main.tsx \
      ./packages/hunk/src/highlightWorkerEntry.ts \
      --outfile hunk-bin
  '';

  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 ./hunk-bin $out/share/hunk/bin/hunk
    cp -r ./packages/hunk/skills $out/share/hunk/
    makeWrapper $out/share/hunk/bin/hunk $out/bin/hunk
    runHook postInstall
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  meta = {
    description = "Terminal diff viewer for agentic changesets";
    homepage = "https://github.com/modem-dev/hunk";
    changelog = "https://github.com/modem-dev/hunk/releases/tag/v${version}";
    license = lib.licenses.mit;
    mainProgram = "hunk";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
}
