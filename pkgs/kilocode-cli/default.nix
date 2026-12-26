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
  platform = platformMap.${system} or (throw "kilocode-cli: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-fBxODWv1MqEGWrXDdct3fYlJ4NMc2jmn9WRH3R1Goas=";
    aarch64-linux = "sha256-npfAiYgnXujkE5ME6SbYn6US/5LElybTI7VClvSLzyU=";
    aarch64-darwin = "sha256-ev5ymZGnw3W0jKKGC9vrbuxs+nzg56tGaOsl5NASUbM=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "kilocode-cli";
  version = "7.11.3";

  src = fetchurl {
    url = "https://registry.npmjs.org/@kilocode/cli-${platform}/-/cli-${platform}-${finalAttrs.version}.tgz";
    hash = hashes.${system};
  };

  sourceRoot = "package";

  nativeBuildInputs = [
    makeWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  dontBuild = true;

  # bun-compiled binary: stripping corrupts the embedded bytecode.
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 bin/kilo $out/bin/kilocode
    ln -s kilocode $out/bin/kilo
    mkdir -p $out/bin/tree-sitter
    cp -r bin/tree-sitter/. $out/bin/tree-sitter/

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
    description = "Open-source AI coding agent for your terminal";
    homepage = "https://kilocode.ai/cli";
    changelog = "https://github.com/Kilo-Org/kilocode/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryBytecode ];
    mainProgram = "kilocode";
    platforms = builtins.attrNames hashes;
  };
})
