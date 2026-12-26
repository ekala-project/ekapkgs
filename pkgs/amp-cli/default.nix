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
  platform = platformMap.${system} or (throw "amp-cli: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-b63iKgx2xvSzUasueypqzlRYC5hhJlTcovbngyf3zEc=";
    aarch64-linux = "sha256-Ud+1QCgY+X4Eljucit4ZIidYoLdIxjuuZnn/SUhxqag=";
    aarch64-darwin = "sha256-6vizldWBejRLbKoMQSmRKyMVZ5KlYz3S/db8DJXM9ME=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "amp-cli";
  version = "0.0.1798257650-gc3bb75";

  src = fetchurl {
    url = "https://static.ampcode.com/cli/${finalAttrs.version}/amp-${platform}";
    hash = hashes.${system};
  };

  dontUnpack = true;

  # bun-compiled binary: stripping corrupts the embedded bytecode.
  dontStrip = true;

  nativeBuildInputs = [
    makeWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  installPhase = ''
    runHook preInstall

    install -Dm755 $src $out/bin/amp

    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/amp \
      --argv0 amp \
      --prefix PATH : ${lib.makeBinPath [ ripgrep ]} \
      --set AMP_SKIP_UPDATE_CHECK 1
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "CLI for Amp, an agentic coding tool from Sourcegraph";
    homepage = "https://ampcode.com/";
    changelog = "https://ampcode.com/chronicle";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "amp";
  };
})
