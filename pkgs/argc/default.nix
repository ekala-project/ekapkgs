{
  lib,
  buildPackages,
  pkgsCross,
  rustPlatform,
  stdenv,
  glibcLocales,
  fetchFromGitHub,
  installShellFiles,
}:

let
  canExecuteHost = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "argc";
  version = "1.25.0";

  src = fetchFromGitHub {
    owner = "sigoden";
    repo = "argc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-k/IBSRvtlzJPoCDRPqtFh+6NUay4Z7zQfq1EXuaPo7Q=";
  };

  cargoHash = "sha256-riBG8cES8paIoEcOt2gYxkBFMYW5YXA9rd3Ba/jfenE=";

  nativeBuildInputs = [ installShellFiles ] ++ lib.optional (!canExecuteHost) buildPackages.argc;

  postInstall = ''
    ARGC=${if canExecuteHost then "\${!outputBin}/bin/argc" else "argc"}

    installShellCompletion --cmd argc \
      --bash <("$ARGC" --argc-completions bash) \
      --fish <("$ARGC" --argc-completions fish) \
      --zsh <("$ARGC" --argc-completions zsh)
  '';

  disallowedReferences = lib.optional (!canExecuteHost) buildPackages.argc;

  env = {
    LANG = "C.UTF-8";
    LOCALE_ARCHIVE = lib.optionalString (
      glibcLocales != null
    ) "${glibcLocales}/lib/locale/locale-archive";
  };

  # The snapshot expects ARGC_VARS unquoted, but the bash in the sandbox prints
  # the base64 value (ending in "==") quoted.
  checkFlags = [ "--skip=cli::parallel" ];

  passthru = {
    tests = {
      # Disabled: cross-compiling any Rust package currently fails to evaluate
      # (infinite recursion in corepkgs' cross llvmPackages via rustc's llvmSharedFor).
      # cross =
      #   (if stdenv.hostPlatform.isAarch64 then pkgsCross.gnu64 else pkgsCross.aarch64-multiplatform).argc;
    };
  };

  meta = {
    description = "Command-line options, arguments and sub-commands parser for bash";
    mainProgram = "argc";
    homepage = "https://github.com/sigoden/argc";
    changelog = "https://github.com/sigoden/argc/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      # or
      asl20
    ];
    platforms = lib.platforms.unix;
  };
})
