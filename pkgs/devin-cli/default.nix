{
  lib,
  stdenvNoCC,
  fetchurl,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

let
  platformMap = {
    x86_64-linux = "x86_64-unknown-linux";
    aarch64-linux = "aarch64-unknown-linux";
    aarch64-darwin = "aarch64-apple-darwin";
  };

  system = stdenvNoCC.hostPlatform.system;
  platform = platformMap.${system} or (throw "devin-cli: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-Hty0Gf07EydiTCRY19CNtlOnYZprV4MQdqf+bInzWJ0=";
    aarch64-linux = "sha256-sh/R0fsPAL3AWtuBzZ4O9TXpauNcqKP3reAItzkbQA8=";
    aarch64-darwin = "sha256-yRfj9+Bw+kFm71bK7xeX6CmOQAA8dHB5pjnJfbsmRAo=";
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "devin-cli";
  version = "3000.18.13";

  src = fetchurl {
    url = "https://static.devin.ai/cli/${finalAttrs.version}/devin-${finalAttrs.version}-${platform}.tar.gz";
    hash = hashes.${system};
  };

  sourceRoot = ".";

  dontConfigure = true;

  dontBuild = true;

  dontStrip = true;

  dontPatchELF = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/devin-cli $out/bin $out/share
    cp -a bin share $out/lib/devin-cli/
    if [ -d $out/lib/devin-cli/share/man ]; then
      mv $out/lib/devin-cli/share/man $out/share/man
    fi
    ln -s $out/lib/devin-cli/bin/devin $out/bin/devin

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
    description = "Cognition's Devin coding agent for the terminal";
    homepage = "https://docs.devin.ai/cli";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "devin";
  };
})
