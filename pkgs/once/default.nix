{
  lib,
  stdenvNoCC,
  fetchurl,
  versionCheckHook,
}:

let
  platformMap = {
    x86_64-linux = "linux-amd64";
    aarch64-linux = "linux-arm64";
    aarch64-darwin = "darwin-arm64";
  };

  system = stdenvNoCC.hostPlatform.system;
  platform = platformMap.${system} or (throw "once: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-B0xHsYuHmnRz3YpmwcqxV2w7uCt4i3ZLJNErhoy2DQE=";
    aarch64-linux = "sha256-TizMoApuTMQShFvjlYFP5Yr9d+p5JGORuSYGqy5ouxs=";
    aarch64-darwin = "sha256-o0Szklo08xCUmp7oR+o2HkNxNrY5MBPlkGC7jNgRyeo=";
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "once";
  version = "0.3.4";

  src = fetchurl {
    url = "https://github.com/basecamp/once/releases/download/v${finalAttrs.version}/once-${platform}";
    hash = hashes.${system};
  };

  dontUnpack = true;

  dontConfigure = true;

  dontBuild = true;

  dontStrip = true;

  dontPatchELF = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 "$src" "$out/bin/once"

    runHook postInstall
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  versionCheckProgramArg = "version";

  meta = {
    description = "CLI and TUI for installing and managing self-hosted web applications";
    homepage = "https://github.com/basecamp/once";
    changelog = "https://github.com/basecamp/once/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "once";
  };
})
