{
  lib,
  fetchFromGitHub,
  buildGoModule,
  git,
  makeWrapper,
  zip,
}:

buildGoModule (finalAttrs: {
  pname = "trufflehog";
  version = "3.100.2";

  src = fetchFromGitHub {
    owner = "trufflesecurity";
    repo = "trufflehog";
    tag = "v${finalAttrs.version}";
    hash = "sha256-UHp/q0uJUfS/tgRfDnxwxS/m7t668xo/lQXNEIL2Cp4=";
  };

  vendorHash = "sha256-fEMCMOLELs7isOv9BA93rvC/xLRSb6KNez+IRPPHinU=";

  nativeBuildInputs = [ makeWrapper ];

  proxyVendor = true;

  ldflags = [
    "-s"
    "-w"
    "-X=github.com/trufflesecurity/trufflehog/v3/pkg/version.BuildVersion=${finalAttrs.version}"
  ];

  # Test like upstream's `make test-community`: the source and analyzer tests
  # fetch credentials from GCP Secret Manager and talk to live services.
  preCheck = ''
    exclude="''${exclude%'\)'}"'\|/pkg/sources\|/pkg/analyzer/analyzers\)'
  '';

  # The git parser tests create repositories; a handler test pipes zip.
  nativeCheckInputs = [
    git
    zip
  ];

  checkFlags =
    let
      # These download test assets, clone repositories from GitHub, resolve
      # google.com or call Google Cloud Storage (TestScanGCS hangs until the
      # test timeout).
      skippedTests = [
        "TestAPKHandler"
        "TestArchiveHandler"
        "TestGitEngine"
        "TestGitEngineWithMirrorAndBareClones"
        "TestHandleHTTPJson"
        "TestHandleLargeHTTPJson"
        "TestOpenValidZipInvalidAPK"
        "TestScanGCS"
        "TestWithNoLocalIP"
      ];
    in
    [ "-skip=^(${lib.concatStringsSep "|" skippedTests})$" ];

  postInstall = ''
    rm $out/bin/{generate,snifftest}

    wrapProgram $out/bin/trufflehog --add-flags --no-update
  '';

  doInstallCheck = true;

  meta = {
    description = "Find credentials all over the place";
    homepage = "https://github.com/trufflesecurity/trufflehog";
    changelog = "https://github.com/trufflesecurity/trufflehog/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.agpl3Only;
    mainProgram = "trufflehog";
  };
})
