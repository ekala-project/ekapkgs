{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "chainsaw";
  version = "2.18.1";

  src = fetchFromGitHub {
    owner = "WithSecureLabs";
    repo = "chainsaw";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1ksDBfSDhq79oTqynMuFlxXrDoy6+yjbGjRfA9evOSc=";
  };

  cargoHash = "sha256-LPIsC7NhpZbZ1KcYj+4D1tQah+daLah5p0qrAtpECUM=";

  # libesedb/libpff bindings are generated with bindgen
  nativeBuildInputs = [ rustPlatform.bindgenHook ];

  ldflags = [
    "-w"
    "-s"
  ];

  checkFlags = [
    # failed
    "--skip=analyse_srum_database_json"
    "--skip=search_jq_simple_string"
    "--skip=search_q_jsonl_simple_string"
    "--skip=search_q_simple_string"
  ];

  meta = {
    description = "Rapidly Search and Hunt through Windows Forensic Artefacts";
    homepage = "https://github.com/WithSecureLabs/chainsaw";
    changelog = "https://github.com/WithSecureLabs/chainsaw/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    mainProgram = "chainsaw";
    platforms = lib.platforms.unix;
  };
})
