{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  installShellFiles,
  libiconv,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "fselect";
  version = "0.10.5";

  src = fetchFromGitHub {
    owner = "jhspetersson";
    repo = "fselect";
    tag = finalAttrs.version;
    sha256 = "sha256-r/4M9Tthnf2UECa5Pq0Z4K4eGkcnXLHpVQrK1Ju5r8o=";
  };

  cargoHash = "sha256-M8R5uqmz4169WYtpJf/AQ4LM2V24DGlaCu1bIkiBfr8=";

  nativeBuildInputs = [ installShellFiles ];

  buildInputs = lib.optional stdenv.hostPlatform.isDarwin libiconv;

  postInstall = ''
    installManPage docs/fselect.1
  '';

  meta = {
    description = "Find files with SQL-like queries";
    homepage = "https://github.com/jhspetersson/fselect";
    license = with lib.licenses; [
      asl20
      mit
    ];
    mainProgram = "fselect";
    platforms = lib.platforms.unix;
  };
})
