{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

let
  platformMap = {
    x86_64-linux = "linux-x64";
    aarch64-linux = "linux-arm64";
    aarch64-darwin = "darwin-arm64";
  };

  system = stdenv.hostPlatform.system;
  platform = platformMap.${system} or (throw "github-copilot-cli: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-W6DrzdbGDjUTfxc5ax3X6vnRwAzYbgubmClcLh3fkDo=";
    aarch64-linux = "sha256-G8gaGS5fcIi4ePlc130myTfK1EnQNPlw2O6KG6NutKQ=";
    aarch64-darwin = "sha256-RvrfOPYXkyMZ5DEhligobO9Y1mvpEs5F57x+C+y8exY=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "github-copilot-cli";
  version = "1.0.129";

  src = fetchurl {
    url = "https://registry.npmjs.org/@github/copilot-${platform}/-/copilot-${platform}-${finalAttrs.version}.tgz";
    hash = hashes.${system};
  };

  sourceRoot = "package";

  nativeBuildInputs = [
    makeWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ stdenv.cc.cc.lib ];

  dontBuild = true;

  # Node single-executable application with an embedded blob.
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/github-copilot-cli $out/bin
    cp -r . $out/lib/github-copilot-cli

    makeWrapper $out/lib/github-copilot-cli/copilot $out/bin/copilot \
      --set-default COPILOT_AUTO_UPDATE false \
      ${lib.optionalString stdenv.hostPlatform.isLinux ''--prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [ stdenv.cc.cc.lib ]
      }"''}

    runHook postInstall
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  versionCheckProgramArg = "--version";

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "GitHub Copilot coding agent for the terminal";
    homepage = "https://github.com/github/copilot-cli";
    changelog = "https://github.com/github/copilot-cli/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "copilot";
  };
})
