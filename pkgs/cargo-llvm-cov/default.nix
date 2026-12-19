{
  lib,
  fetchFromGitHub,
  rustPlatform,
  llvmPackages_19 ? null,
  gitMinimal,
}:

let
  pname = "cargo-llvm-cov";
  version = "0.9.4";

  owner = "taiki-e";
  homepage = "https://github.com/${owner}/${pname}";

  llvm = if llvmPackages_19 != null then llvmPackages_19.llvm else null;
in

rustPlatform.buildRustPackage (finalAttrs: {
  inherit pname version;

  src = fetchFromGitHub {
    inherit owner;
    repo = "cargo-llvm-cov";
    tag = "v${version}";
    hash = "sha256-8LczSHRZNG6Me/hIy85p9yT7iSV+dOqw4VcWQj049iI=";
  };

  cargoHash = "sha256-tzgHhnoIKtL4eF/M1pLnSHevFGeORF2PQ7n+WsPvkaY=";

  env = lib.optionalAttrs (llvm != null) {
    LLVM_COV = "${llvm}/bin/llvm-cov";
    LLVM_PROFDATA = "${llvm}/bin/llvm-profdata";
  };

  nativeCheckInputs = [
    gitMinimal
  ];

  preCheck = ''
    export HOME=$(mktemp -d)
    git init -b main
    git add .
  '';

  checkFlags = [
    "--skip=trybuild"
    "--skip=ui_test"
  ];

  meta = {
    inherit homepage;
    changelog = homepage + "/blob/v${version}/CHANGELOG.md";
    description = "Cargo subcommand to easily use LLVM source-based code coverage";
    mainProgram = "cargo-llvm-cov";
    license = with lib.licenses; [
      asl20
      mit
    ];
    platforms = lib.platforms.unix;
  };
})
