{
  lib,
  stdenvNoCC,
  fetchurl,
  versionCheckHook,
}:

let
  platformMap = {
    x86_64-linux = "x86_64";
    aarch64-linux = "aarch64";
  };

  system = stdenvNoCC.hostPlatform.system;
  platform = platformMap.${system} or (throw "herdr: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-FNnovItKngEY13wyJm921GHwm0A0LrI3UpYL2J9Zkp0=";
    aarch64-linux = "sha256-F9dTby2lCFlSNoDvJ53/ysjkojX05G/o2mwuxEFBiXw=";
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "herdr";
  version = "0.9.5";

  src = fetchurl {
    url = "https://github.com/herdrdev/herdr/releases/download/v${finalAttrs.version}/herdr-linux-${platform}";
    hash = hashes.${system};
  };

  dontUnpack = true;

  dontConfigure = true;

  dontBuild = true;

  dontStrip = true;

  dontPatchELF = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 "$src" "$out/bin/herdr"

    runHook postInstall
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  versionCheckProgramArg = "--version";

  meta = {
    description = "Terminal workspace manager for AI coding agents";
    homepage = "https://github.com/herdrdev/herdr";
    changelog = "https://github.com/herdrdev/herdr/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "herdr";
  };
})
