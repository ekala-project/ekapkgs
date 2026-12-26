{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  bash,
  coreutils,
  zlib,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

let
  platformMap = {
    x86_64-linux = "linux/x64";
    aarch64-linux = "linux/arm64";
    aarch64-darwin = "darwin/arm64";
  };

  system = stdenv.hostPlatform.system;
  platform = platformMap.${system} or (throw "cursor-cli: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-o+MDQhB9GJJeyPDKrd/a6hh+oFt9hJglnDTju7VjUJQ=";
    aarch64-linux = "sha256-nkA2Yzx/NHVKM1FWh2pb0lfJc4fo8t45J3IF7LqqAE0=";
    aarch64-darwin = "sha256-m8bZqZ/ncQFRdaGY3C/XJ9XXguvBLLG0ZCrToux0GJo=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "cursor-cli";
  version = "2026.12.23-045d656";

  src = fetchurl {
    url = "https://downloads.cursor.com/lab/${finalAttrs.version}/${platform}/agent-cli-package.tar.gz";
    hash = hashes.${system};
  };

  sourceRoot = "dist-package";

  nativeBuildInputs = [
    makeWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  buildInputs = [
    bash
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    stdenv.cc.cc.lib
    zlib
  ];

  dontConfigure = true;

  dontBuild = true;

  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/cursor-cli $out/bin
    cp -a . $out/lib/cursor-cli/
    makeWrapper $out/lib/cursor-cli/cursor-agent $out/bin/cursor-agent \
      --prefix PATH : ${lib.makeBinPath [ coreutils ]} \
      --add-flags "--disable-auto-update"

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
    description = "Cursor Agent coding assistant for the terminal";
    homepage = "https://cursor.com/cli";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "cursor-agent";
  };
})
