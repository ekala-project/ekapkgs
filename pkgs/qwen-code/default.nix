{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  nodejs,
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
  platform = platformMap.${system} or (throw "qwen-code: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-IN/nu6RFBgPWnTm5giUdH9E07gA8YO/JBg/Fjrj4Qn0=";
    aarch64-linux = "sha256-qKCc6TIOWCqQ3a6wHjUKe0VaS9IVusrsrC7eAuajEe4=";
    aarch64-darwin = "sha256-PZMkWuR/OA9RyBGamEzrHWfcDoKK+FSmIJqnPpaSs0E=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "qwen-code";
  version = "0.35.1";

  src = fetchurl {
    url = "https://github.com/QwenLM/qwen-code/releases/download/v${finalAttrs.version}/qwen-code-${platform}.tar.gz";
    hash = hashes.${system};
  };

  nativeBuildInputs = [
    makeWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  buildInputs = [ nodejs ] ++ lib.optionals stdenv.hostPlatform.isLinux [ stdenv.cc.cc.lib ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    # Keep the platform-specific Node addons and helper programs, but use
    # the packaged Node.js and ripgrep instead of the bundled copies.
    mkdir -p $out/lib/qwen-code
    cp -r lib/. $out/lib/qwen-code/
    ln -sf ${lib.getExe ripgrep} $out/lib/qwen-code/vendor/ripgrep/*/rg

    makeWrapper ${lib.getExe nodejs} $out/bin/qwen \
      --add-flags "$out/lib/qwen-code/cli-entry.js" \
      --set QWEN_CODE_LAUNCHER_PATH "$out/bin/qwen" \
      --set QWEN_CODE_SKIP_UPDATE_CHECK_ONCE true

    runHook postInstall
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  versionCheckProgramArg = "--version";

  passthru.ekapkgs-update = {
    github-repo = "QwenLM/qwen-code";
    version-regex = "^v([0-9]+\\.[0-9]+\\.[0-9]+)$";
  };

  meta = {
    description = "Terminal coding agent powered by Qwen models";
    homepage = "https://qwenlm.github.io/qwen-code-docs/";
    changelog = "https://github.com/QwenLM/qwen-code/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    sourceProvenance = [
      lib.sourceTypes.binaryBytecode
      lib.sourceTypes.binaryNativeCode
    ];
    platforms = builtins.attrNames hashes;
    mainProgram = "qwen";
  };
})
