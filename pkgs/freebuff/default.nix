{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  ripgrep,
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
  platform = platformMap.${system} or (throw "freebuff: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-g4SIA1/Jrw/D8DIIjbQzS1oUk+NHYznmwKRF1IgPoW0=";
    aarch64-linux = "sha256-gS3Yv3113t6ltmPmCt3IqBYyC+naCF4QbgonIoqL9hw=";
    aarch64-darwin = "sha256-7L/lpskmNRScS4ahXvihuHKYr0u5+aOvJ1Hc+SjyQvM=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "freebuff";
  version = "0.2.39";

  src = fetchurl {
    url = "https://github.com/CodebuffAI/codebuff-community/releases/download/freebuff-v${finalAttrs.version}/freebuff-${platform}.tar.gz";
    hash = hashes.${system};
  };

  nativeBuildInputs = [
    makeWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  sourceRoot = ".";

  # bun-compiled binary: stripping corrupts the embedded bytecode.
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    install -m755 freebuff $out/bin/freebuff
    install -m644 tree-sitter.wasm $out/bin/tree-sitter.wasm

    wrapProgram $out/bin/freebuff \
      --argv0 freebuff \
      --prefix PATH : ${lib.makeBinPath [ ripgrep ]}

    runHook postInstall
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  versionCheckProgramArg = "--version";

  # The repo's v* releases are Codebuff; Freebuff releases are tagged freebuff-v*.
  passthru.ekapkgs-update.version-regex = "^freebuff-v([0-9]+\\.[0-9]+\\.[0-9]+)$";

  meta = {
    description = "Free coding agent from Codebuff";
    homepage = "https://freebuff.com";
    changelog = "https://github.com/CodebuffAI/codebuff-community/releases/tag/freebuff-v${finalAttrs.version}";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "freebuff";
  };
})
