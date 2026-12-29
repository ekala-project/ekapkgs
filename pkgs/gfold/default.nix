{
  fetchFromGitHub,
  lib,
  mold,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "gfold";
  version = "2026.12.1";

  src = fetchFromGitHub {
    owner = "nickgerace";
    repo = "gfold";
    tag = finalAttrs.version;
    hash = "sha256-i0AWjnniuBJu9XEj4IrcEcMMqjM0nNMqv91mg62ndFI=";
  };

  nativeBuildInputs = [ mold ];

  cargoHash = "sha256-S067qAvdUnFcc/ws/Rx9R7fRPJarqw0IxOJdmz5OUFk=";

  meta = {
    description = "CLI tool to help keep track of your Git repositories, written in Rust";
    homepage = "https://github.com/nickgerace/gfold";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
    mainProgram = "gfold";
  };
})
