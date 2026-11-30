{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  unzip,
  fzf,
  ripgrep,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  writeShellScriptBin,
}:

let
  version = "2.4.3";

  platformMap = {
    x86_64-linux = {
      asset = "opencode-linux-x64.tar.gz";
      isZip = false;
    };
    aarch64-linux = {
      asset = "opencode-linux-arm64.tar.gz";
      isZip = false;
    };
    aarch64-darwin = {
      asset = "opencode-darwin-arm64.zip";
      isZip = true;
    };
  };

  platform = stdenv.hostPlatform.system;
  platformInfo = platformMap.${platform} or (throw "opencode: unsupported system ${platform}");

  hashes = {
    x86_64-linux = "sha256-G/UJ6AVbAGk78U0WI/10cSp8bBB1ZeKs84BElE51Ndc=";
    aarch64-linux = "sha256-bHOQo5GRewwkGhUwsu+0CsclXZosSd02P1x9yBeK2us=";
    aarch64-darwin = "sha256-gaerz0WH4tSP+BQgakGun/OTfv7BVetOdNS6A05ngjM=";
  };
in
stdenv.mkDerivation {
  pname = "opencode";
  inherit version;

  src = fetchurl {
    url = "https://github.com/anomalyco/opencode/releases/download/v${version}/${platformInfo.asset}";
    hash = hashes.${platform};
  };

  nativeBuildInputs = [
    makeWrapper
  ]
  ++ lib.optionals platformInfo.isZip [ unzip ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ stdenv.cc.cc.lib ];

  dontConfigure = true;

  dontBuild = true;

  # otherwise strip removes the compressed typescript code
  dontStrip = true;

  unpackPhase =
    ""
    + lib.optionalString platformInfo.isZip ''
      unzip $src
    ''
    + lib.optionalString (!platformInfo.isZip) ''
      tar -xzf $src
    ''
    + "";

  installPhase = ''
    mkdir -p $out/bin
    install -m755 opencode $out/bin/opencode
    wrapProgram $out/bin/opencode \
      --prefix PATH : ${
        lib.makeBinPath [
          fzf
          ripgrep
        ]
      }
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    (writeShellScriptBin "sysctl" "echo 0")
  ];

  versionCheckKeepEnvironment = "PATH";

  meta = {
    description = "AI coding agent built for the terminal";
    homepage = "https://github.com/anomalyco/opencode";
    changelog = "https://github.com/anomalyco/opencode/releases/tag/v${version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    mainProgram = "opencode";
  };
}
