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
    x86_64-linux = "sha256-bkbwAahjTKI0Zi6SyrQHm1RaU4KQWWkA2hxlZ9urTOc=";
    aarch64-linux = "sha256-G13WDhBay8WLJbJYKSdBfB0DC7u9kopHQ/rl1au9Z14=";
    aarch64-darwin = "sha256-28cgCXMA5CtxCxHM4tZk/ct53Z8UDyAfCo6k7UdEjRA=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "freebuff";
  version = "0.2.40";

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
