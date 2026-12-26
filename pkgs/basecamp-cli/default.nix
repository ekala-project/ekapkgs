{
  lib,
  stdenvNoCC,
  fetchurl,
  installShellFiles,
  makeWrapper,
  versionCheckHook,
}:

let
  platformMap = {
    x86_64-linux = "linux_amd64";
    aarch64-linux = "linux_arm64";
    aarch64-darwin = "darwin_arm64";
  };

  system = stdenvNoCC.hostPlatform.system;
  platform = platformMap.${system} or (throw "basecamp-cli: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-IziY+fHuT4fXS94WgYygeZxrd0TweOTlZBAQM3rsRQg=";
    aarch64-linux = "sha256-ETBwf4CkRguuJ5V+uDEV2K/6/5wplkaLuIuwoB8hW2Y=";
    aarch64-darwin = "sha256-Hx/deC5BCkWXRBkkz91FNxgwFNNtrnXWL9Kx4R5Csfs=";
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "basecamp-cli";
  version = "0.35.0";

  src = fetchurl {
    url = "https://github.com/basecamp/basecamp-cli/releases/download/v${finalAttrs.version}/basecamp_${finalAttrs.version}_${platform}.tar.gz";
    hash = hashes.${system};
  };

  sourceRoot = ".";

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
  ];

  dontConfigure = true;

  dontBuild = true;

  dontStrip = true;

  dontPatchELF = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 basecamp $out/lib/basecamp-cli/basecamp
    makeWrapper $out/lib/basecamp-cli/basecamp $out/bin/basecamp \
      --set-default BASECAMP_NO_UPDATE_CHECK 1

    if [ -d completions ]; then
      installShellCompletion --cmd basecamp \
        --bash completions/basecamp.bash \
        --fish completions/basecamp.fish \
        --zsh completions/_basecamp
    fi

    runHook postInstall
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  versionCheckProgramArg = "--version";

  meta = {
    description = "CLI for Basecamp project management";
    homepage = "https://github.com/basecamp/basecamp-cli";
    changelog = "https://github.com/basecamp/basecamp-cli/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "basecamp";
  };
})
