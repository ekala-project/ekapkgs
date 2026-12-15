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
  version = "0.2.38";

  platformMap = {
    x86_64-linux = "linux-x64";
    aarch64-linux = "linux-arm64";
    aarch64-darwin = "darwin-arm64";
  };

  system = stdenv.hostPlatform.system;
  platform = platformMap.${system} or (throw "freebuff: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-BxKzZToMBrsL0aqbeN7lGYKimy7dXP8vHBAHzno1XhM=";
    aarch64-linux = "sha256-zWji5BKVV4pUXNAgQ3+5E8+26arCRzGRVnWZhZObJw8=";
    aarch64-darwin = "sha256-5Ub6sl+EWfLX3T+WYW38teq4qHgxT9R3o/wBosfW0j4=";
  };
in
stdenv.mkDerivation {
  pname = "freebuff";
  inherit version;

  src = fetchurl {
    url = "https://github.com/CodebuffAI/codebuff-community/releases/download/freebuff-v${version}/freebuff-${platform}.tar.gz";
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
    mkdir -p $out/bin
    install -m755 freebuff $out/bin/freebuff
    install -m644 tree-sitter.wasm $out/bin/tree-sitter.wasm

    # TODO(corepkgs): add ripgrep to the runtime PATH
    wrapProgram $out/bin/freebuff --argv0 freebuff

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
    changelog = "https://github.com/CodebuffAI/codebuff-community/releases";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    mainProgram = "freebuff";
  };
}
