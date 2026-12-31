{
  lib,
  fetchFromGitHub,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "evtx";
  version = "0.18.0";

  src = fetchFromGitHub {
    owner = "omerbenamram";
    repo = "evtx";
    tag = "v${finalAttrs.version}";
    # samples/dlls/*.dll are Git LFS objects that the tests parse
    forceFetchGit = true;
    fetchLFS = true;
    hash = "sha256-r/k8mjNUBtJUZ70jyegbiq0M1XgQ5GxvjNFhyzSWiZA=";
  };

  cargoHash = "sha256-iE7N6AbhZkRGEiYNP8KINivLBepdmWG+KrC7o/kzph8=";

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
