{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  bash,
  coreutils,
  gawk,
  gitMinimal,
  tar,
  openssh,
  procps,
  testers,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "openresearch";
  version = "0.2.32";

  src = fetchFromGitHub {
    owner = "alphaXiv";
    repo = "OpenResearch";
    tag = "v${finalAttrs.version}";
    hash = "sha256-p24LNov+dLGScArMGliqNhOkm4s3EtGGhMczJrtnHeE=";
  };

  cargoHash = "sha256-lyQiODbh36hcTp4jeHFX55FVSuCcSjVQwQ1zxQAOVmU=";

  nativeBuildInputs = [ makeWrapper ];

  postPatch = ''
    substituteInPlace $(grep -rl '#!/bin/sh' src) \
      --replace-fail '#!/bin/sh' '#!${bash}/bin/sh'
    # The web UI (ui/, pnpm 12) is not built; allow release builds without
    # ui/dist so `orx up` serves its built-in "not built" page instead
    substituteInPlace src/commands/up.rs \
      --replace-fail '#[cfg_attr(debug_assertions, allow_missing = true)]' '#[allow_missing = true]' \
      --replace-fail '#[cfg(not(debug_assertions))]' '#[cfg(any())]'
  '';

  preCheck = ''
    export HOME=$(mktemp -d)
  '';

  dontUseCargoParallelTests = true; # ETXTBSY: tests write+exec scripts

  nativeCheckInputs = [
    bash
    coreutils
    gawk
    gitMinimal
    tar
    openssh
    procps
  ];

  postInstall = ''
    wrapProgram $out/bin/orx \
      --prefix PATH : ${
        lib.makeBinPath ([
          bash
          coreutils
          gitMinimal
          tar
          openssh
          procps
          # TODO(corepkgs): add xdg-utils for opening URLs
        ])
      } \
      --set OPENRESEARCH_CLI_DISABLE_UPDATE 1 \
      --set ORX_NO_UPDATE_CHECK 1
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    version = finalAttrs.version;
  };

  meta = {
    description = "Local-first workspace for research agents and autoresearch";
    homepage = "https://openresearch.sh/";
    changelog = "https://github.com/alphaXiv/OpenResearch/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "orx";
    platforms = lib.platforms.unix;
  };
})
