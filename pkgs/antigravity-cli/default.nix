{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  writableTmpDirAsHomeHook,
}:

let
  platformMap = {
    x86_64-linux = "linux_x64";
    aarch64-linux = "linux_arm64";
    aarch64-darwin = "mac_arm64";
  };

  system = stdenvNoCC.hostPlatform.system;
  platform = platformMap.${system} or (throw "antigravity-cli: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-igjDHFOSE96icFD3L8LLBAwiyYx60Woh08OStv12oWM=";
    aarch64-linux = "sha256-WynqkDsxFnLz/JzTb1OGmkzY/mHMMfRoI5S/gEJenN0=";
    aarch64-darwin = "sha256-H9OvIaJu6jtDhD5lBHzHvj2P5rSruTfuVhGEvLF0XIo=";
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "antigravity-cli";
  version = "1.6.6";

  src = fetchurl {
    url = "https://github.com/google-antigravity/antigravity-cli/releases/download/${finalAttrs.version}/agy_cli_${platform}.tar.gz";
    hash = hashes.${system};
  };

  strictDeps = true;

  sourceRoot = ".";

  nativeBuildInputs = [
    makeWrapper
  ]
  ++ lib.optionals stdenvNoCC.hostPlatform.isElf [ autoPatchelfHook ];

  dontConfigure = true;

  dontBuild = true;

  dontStrip = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 antigravity $out/bin/agy
    wrapProgram $out/bin/agy \
      --set AGY_CLI_DISABLE_AUTO_UPDATE true

    runHook postInstall
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ writableTmpDirAsHomeHook ];

  installCheckPhase = ''
    runHook preInstallCheck

    $out/bin/agy --help >/dev/null

    runHook postInstallCheck
  '';

  meta = {
    description = "Google's Go-based terminal user interface (TUI) agent client";
    homepage = "https://antigravity.google";
    changelog = "https://github.com/google-antigravity/antigravity-cli/releases/tag/${finalAttrs.version}";
    license = lib.licenses.unfree;
    platforms = builtins.attrNames hashes;
    mainProgram = "agy";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
