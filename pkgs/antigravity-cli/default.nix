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
    x86_64-linux = "sha256-ZwNMkPvYmlC/R0oQMcKu+KSvkjPum6sIWhA2Ns1Bf/A=";
    aarch64-linux = "sha256-7q3hsrTxO7lQwezuogK6PtNHbdwJo1buRCxxEpM2FWQ=";
    aarch64-darwin = "sha256-PvsteL2PDSL6gRSwTJFbJCUR/nyFfruharcKcSb6Wtg=";
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "antigravity-cli";
  version = "1.6.4";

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
