{
  lib,
  fetchFromGitHub,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ox";
  version = "0.8.0";

  src = fetchFromGitHub {
    owner = "curlpipe";
    repo = "ox";
    tag = finalAttrs.version;
    hash = "sha256-qVFEQ8t6zbhZySVqgQLFk/9LRB9R21YJESC3N4QBybg=";
  };

  cargoHash = "sha256-0t6Dqu1MctwtFEh2YCxS5cIFsyCheKu/zjVxMSPZ7wQ=";

  nativeInstallCheckInputs = [
  ];

  doInstallCheck = true;

  versionCheckProgram = "${placeholder "out"}/bin/${finalAttrs.meta.mainProgram}";

  meta = {
    description = "Independent Rust text editor that runs in your terminal";
    homepage = "https://github.com/curlpipe/ox";
    changelog = "https://github.com/curlpipe/ox/releases/tag/${finalAttrs.version}";
    license = lib.licenses.gpl2Only;
    mainProgram = "ox";
  };
})
