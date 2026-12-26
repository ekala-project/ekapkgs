{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeBinaryWrapper,
}:

let
  platformMap = {
    x86_64-linux = "linux-x64";
    aarch64-linux = "linux-arm64";
    aarch64-darwin = "darwin-arm64";
  };

  system = stdenv.hostPlatform.system;
  platform = platformMap.${system} or (throw "ori: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-vVrbwaMzTvfZWaXqMidA7+lZiIR8bxJpxIEb9DXg7uU=";
    aarch64-linux = "sha256-KPT48NNsKJUxd/h+WaQr003qyfb+eZAu7fchkyA+ui4=";
    aarch64-darwin = "sha256-EKMWZZMM5HCcIP97UgCaWj8BZGD6vaI5/zMbEeAXTOg=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "ori";
  version = "0.20.5-7dddde5b";

  src = fetchurl {
    url = "https://github.com/OpenRouterLabs/ori-releases/releases/download/cli-${finalAttrs.version}/ori-${platform}";
    hash = hashes.${system};
  };

  dontUnpack = true;

  # bun-compiled binary: stripping corrupts the embedded bytecode.
  dontStrip = true;

  nativeBuildInputs = [
    makeBinaryWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  installPhase = ''
    runHook preInstall

    install -Dm755 $src $out/bin/ori
    wrapProgram $out/bin/ori --set-default ORI_TELEMETRY 0

    runHook postInstall
  '';

  # ori prints the build hash with '+' (0.20.5+7dddde5b) while the release tag
  # spells it with '-', so the stock versionCheckHook grep can never match.
  doInstallCheck = true;

  installCheckPhase = ''
    runHook preInstallCheck

    HOME=$(mktemp -d) $out/bin/ori --version | grep -F "${
      lib.replaceStrings [ "-" ] [ "+" ] finalAttrs.version
    }"

    runHook postInstallCheck
  '';

  passthru.ekapkgs-update.version-regex = "^cli-(.+)$";

  meta = {
    description = "OpenRouter CLI for managing agent environments across coding tools";
    homepage = "https://openrouter.ai/labs/ori";
    changelog = "https://github.com/OpenRouterLabs/ori-releases/releases/tag/cli-${finalAttrs.version}";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "ori";
  };
})
