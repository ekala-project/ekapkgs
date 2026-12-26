{
  lib,
  stdenvNoCC,
  fetchurl,
  installShellFiles,
  versionCheckHook,
}:

let
  platformMap = {
    x86_64-linux = "linux_amd64";
    aarch64-linux = "linux_arm64";
    aarch64-darwin = "darwin_arm64";
  };

  system = stdenvNoCC.hostPlatform.system;
  platform = platformMap.${system} or (throw "hey-cli: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-riSHOP8SmHYB/qUtBLtZCsCm5qEvXF8QJjPulhrSnXA=";
    aarch64-linux = "sha256-3hd+JdBpy9AYV5ZsdwAz9he7iEPqel8Td6Fodu7NXCM=";
    aarch64-darwin = "sha256-yRf78+TvTsOhr3O6QWjf2xAFgHXDEEqM+Vt2mH1Atv0=";
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "hey-cli";
  version = "1.15.0";

  src = fetchurl {
    url = "https://github.com/basecamp/hey-cli/releases/download/v${finalAttrs.version}/hey_${finalAttrs.version}_${platform}.tar.gz";
    hash = hashes.${system};
  };

  sourceRoot = ".";

  nativeBuildInputs = [ installShellFiles ];

  dontConfigure = true;

  dontBuild = true;

  dontStrip = true;

  dontPatchELF = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 hey $out/bin/hey

    if [ -d completions ]; then
      installShellCompletion --cmd hey \
        --bash completions/hey.bash \
        --fish completions/hey.fish \
        --zsh completions/_hey
    fi

    runHook postInstall
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  versionCheckProgramArg = "--version";

  meta = {
    description = "CLI for HEY email";
    homepage = "https://github.com/basecamp/hey-cli";
    changelog = "https://github.com/basecamp/hey-cli/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "hey";
  };
})
