{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  autoPatchelfHook,
  lttng-ust,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

let
  platformMap = {
    x86_64-linux = "linux-x86_64";
    aarch64-linux = "linux-aarch64";
    aarch64-darwin = "macos-aarch64";
  };

  system = stdenv.hostPlatform.system;
  platform = platformMap.${system} or (throw "grok: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-vqtVh02ADQwSlG80nyUI6Dxkz0dzwD83dhHa/PMOb28=";
    aarch64-linux = "sha256-xECD5TAruerparbSqLZQnSbocd7DVoMt0+YMTL9/Tw4=";
    aarch64-darwin = "sha256-VqYdHSoGNu9YH6GH+eHq8T1wdXYDXIv7BkU8ZzdCitY=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "grok";
  version = "2.0.25";

  src = fetchurl {
    url = "https://storage.googleapis.com/grok-build-public-artifacts/cli/unified/agent-host-${finalAttrs.version}-${platform}";
    hash = hashes.${system};
  };

  dontUnpack = true;

  dontStrip = true;

  nativeBuildInputs = [
    makeWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ lttng-ust ];

  installPhase = ''
    runHook preInstall

    install -Dm755 $src $out/libexec/grok/grok

    makeWrapper $out/libexec/grok/grok $out/libexec/grok/grok-launcher \
      --argv0 grok \
      --set GROK_DISABLE_AUTOUPDATER 1

    makeWrapper $out/libexec/grok/grok $out/libexec/grok/agent-launcher \
      --argv0 agent \
      --set GROK_DISABLE_AUTOUPDATER 1

    mkdir -p $out/bin
    ln -s $out/libexec/grok/grok-launcher $out/bin/grok
    ln -s $out/libexec/grok/agent-launcher $out/bin/agent

    runHook postInstall
  '';

  doInstallCheck = true;

  versionCheckProgram = "${placeholder "out"}/libexec/grok/grok-launcher";

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "xAI's coding agent for the terminal";
    homepage = "https://grok.com/product/build";
    changelog = "https://grok.com/product/build/changelog";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "grok";
    platforms = builtins.attrNames hashes;
  };
})
