{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
  makeWrapper,
  nodejs,
  ripgrep,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "gemini-cli";
  version = "0.74.1";

  src = fetchurl {
    url = "https://github.com/google-gemini/gemini-cli/releases/download/v${finalAttrs.version}/gemini-cli-bundle.zip";
    hash = "sha256-fTw1ipk8tSbJbhjVDL6lQo8ZL5J900nVr5/eWS/zdxs=";
  };

  nativeBuildInputs = [
    unzip
    makeWrapper
  ];

  buildInputs = [ nodejs ];

  dontUnpack = true;

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    bundle="$out/share/gemini-cli"
    mkdir -p "$bundle"
    unzip -q "$src" -d "$bundle"

    # Use the bundled search-tool layout without changing trusted system paths.
    ln -s ${lib.getExe ripgrep} "$bundle/rg-${stdenvNoCC.hostPlatform.node.platform}-${stdenvNoCC.hostPlatform.node.arch}"

    # Leave upgrades to the package manager.
    sed -Ei '/enableAutoUpdate(Notification)?: \{/,/\}/ s/default: true/default: false/' "$bundle"/chunk-*.js

    makeWrapper ${lib.getExe nodejs} "$out/bin/gemini" \
      --add-flags "$bundle/gemini.js"

    runHook postInstall
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  versionCheckProgramArg = "--version";

  passthru.ekapkgs-update = {
    github-repo = "google-gemini/gemini-cli";
    version-regex = "^v([0-9]+\\.[0-9]+\\.[0-9]+)$";
  };

  meta = {
    description = "Google Gemini coding agent for the terminal";
    homepage = "https://geminicli.com/";
    changelog = "https://github.com/google-gemini/gemini-cli/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryBytecode ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "gemini";
  };
})
