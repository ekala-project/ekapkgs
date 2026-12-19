{
  lib,
  fetchFromGitHub,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "evtx";
  version = "0.16.1";

  src = fetchFromGitHub {
    owner = "omerbenamram";
    repo = "evtx";
    tag = "v${finalAttrs.version}";
    # samples/dlls/*.dll are Git LFS objects that the tests parse
    forceFetchGit = true;
    fetchLFS = true;
    hash = "sha256-HeKkhSPQhLJV20WZrvhvG4Z1u872bH8r8CKxjg6E3Wk=";
  };

  cargoHash = "sha256-v0Areav/CHwmV9FoEzzMT2lnsOUyO/L62OmdoVR+ieQ=";

  postPatch = ''
    # CLI tests will fail in the sandbox
    rm tests/test_cli_interactive.rs
  '';

  meta = {
    description = "Parser for the Windows XML Event Log (EVTX) format";
    homepage = "https://github.com/omerbenamram/evtx";
    changelog = "https://github.com/omerbenamram/evtx/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = with lib.licenses; [
      asl20 # or
      mit
    ];
    mainProgram = "evtx_dump";
    platforms = lib.platforms.unix;
  };
})
