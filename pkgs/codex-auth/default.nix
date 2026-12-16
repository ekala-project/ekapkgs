{
  lib,
  buildZigPackage,
  fetchFromGitHub,
  makeWrapper,
  nodejs,
  curl,
  versionCheckHook,
}:

buildZigPackage (finalAttrs: {
  pname = "codex-auth";
  version = "0.3.1";

  zigHash = null;

  src = fetchFromGitHub {
    owner = "loongphy";
    repo = "codex-auth";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dPkc7L0Vz0BCUDfSkyWkUlvsFogGdB/ipNt8jgst1fU=";
  };

  nativeBuildInputs = [ makeWrapper ];

  doCheck = true;

  nativeCheckInputs = [ curl ];

  postInstall = ''
    wrapProgram $out/bin/codex-auth \
      --set CODEX_AUTH_NODE_EXECUTABLE ${lib.getExe nodejs} \
      --prefix PATH : ${lib.makeBinPath [ curl ]}
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "CLI tool for switching Codex accounts";
    homepage = "https://github.com/loongphy/codex-auth";
    changelog = "https://github.com/loongphy/codex-auth/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.fromSource ];
    mainProgram = "codex-auth";
    platforms = lib.platforms.unix;
  };
})
