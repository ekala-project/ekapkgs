{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  gitMinimal,
}:

buildGoModule (finalAttrs: {
  pname = "d2";
  version = "0.12.2";

  src = fetchFromGitHub {
    owner = "terrastruct";
    repo = "d2";
    tag = "v${finalAttrs.version}";
    hash = "sha256-w8pP34+NYwP89VD1k9wvKXdFzK8RI2UJApqtiXdNxio=";
  };

  vendorHash = "sha256-1G+nVpkqNmt9Pes/KH0OrFtuUnscEcHEjnsL1FD4gCw=";

  # ci/ holds release tooling whose tests need a full coreutils PATH
  excludedPackages = [
    "./ci"
    "./e2etests"
  ];

  ldflags = [
    "-s"
    "-w"
    "-X oss.terrastruct.com/d2/lib/version.Version=v${finalAttrs.version}"
  ];

  # Golden-file tests shell out to git diff
  nativeCheckInputs = [ gitMinimal ];

  checkFlags = [
    "-skip=^(${
      lib.concatStringsSep "|" [
        # Writes a fake ffmpeg script that calls /bin/sleep
        "TestVideoEncoderFailuresPreserveDestination"
        # Runs go list for other platforms, which needs the module proxy
        "TestRasterPackageHasNoIOCapabilities"
      ]
    })$"
  ];

  nativeBuildInputs = [
    installShellFiles
  ];

  postInstall = ''
    installManPage ci/release/template/man/d2.1
  '';

  meta = {
    description = "Modern diagram scripting language that turns text to diagrams";
    mainProgram = "d2";
    homepage = "https://d2lang.com";
    license = lib.licenses.mpl20;
  };
})
