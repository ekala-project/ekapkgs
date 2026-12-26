{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  versionCheckHook,
}:

let
  platformMap = {
    x86_64-linux = "x86-linux";
    aarch64-linux = "aarch64-linux";
    aarch64-darwin = "aarch64-macos";
  };

  system = stdenvNoCC.hostPlatform.system;
  platform = platformMap.${system} or (throw "muse-code: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-zTQhHKPiKhhHEIwOomMaVPXmgrXEzNojEkQ2hc3kCa8=";
    aarch64-linux = "sha256-yh9xA0Vj0VQtig06eM8fLswaqTQvopdt5m3j8E4QKhM=";
    aarch64-darwin = "sha256-WRInfDcPWIIWsYLS35t0fPDP4BnLaNSz6ltKRkK94nI=";
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "muse-code";
  version = "1.5.5-R11585.1";

  src = fetchurl {
    url = "https://lookaside.facebook.com/lookaside/muse/download/?channel=muse&version=${finalAttrs.version}&file=muse-${platform}";
    hash = hashes.${system};
  };

  dontUnpack = true;

  nativeBuildInputs = lib.optionals stdenvNoCC.hostPlatform.isLinux [ autoPatchelfHook ];

  installPhase = ''
    runHook preInstall

    install -Dm755 $src $out/bin/muse

    runHook postInstall
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "Meta's terminal coding agent";
    homepage = "https://dev.meta.ai/";
    changelog = "https://dev.meta.ai/docs/muse-code/changelog";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "muse";
  };
})
