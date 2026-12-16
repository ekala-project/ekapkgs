{
  lib,
  fetchFromGitHub,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "evtx";
  version = "0.17.0";

  src = fetchFromGitHub {
    owner = "omerbenamram";
    repo = "evtx";
    tag = "v${finalAttrs.version}";
    # samples/dlls/*.dll are Git LFS objects that the tests parse
    forceFetchGit = true;
    fetchLFS = true;
    hash = "sha256-tutCsf+kl7o//Ffazj1/5rm0OOQIyl+pQxIBFABLWvs=";
  };

  cargoHash = "sha256-TDpQf9LIuvQHm+yPm732PtC3OGPz6DMnSwqQ0BSj/14=";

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
  };
})
