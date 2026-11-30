{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "grcov";
  version = "0.10.9";

  src = fetchFromGitHub {
    owner = "mozilla";
    repo = "grcov";
    tag = "v${finalAttrs.version}";
    hash = "sha256-M9oZb1E0YjkOgQQapwxHt8ghl+FacmIlPrPeisRHKMc=";
  };

  cargoHash = "sha256-ZGrVjMB/71KCMc4a3m4wULaunlkj4/Z11raaZ1aTi0U=";

  # tests do not find grcov path correctly
  checkFlags =
    let
      skipList = [
        "test_coveralls_service_job_id_is_not_sufficient"
        "test_coveralls_service_name_is_not_sufficient"
        "test_coveralls_works_with_just_service_name_and_job_id_args"
        "test_coveralls_works_with_just_token_arg"
        "test_integration"
        "test_integration_guess_single_file"
        "test_integration_zip_dir"
        "test_integration_zip_zip"
        "test_llvm_aggregate_profraws"
        "test_profdatas_to_lcov"
        "test_profraws_to_lcov"
        "test_wrong_binary_file"
      ];
    in
    builtins.map (x: "--skip=" + x) skipList;

  meta = {
    description = "Rust tool to collect and aggregate code coverage data for multiple source files";
    mainProgram = "grcov";
    homepage = "https://github.com/mozilla/grcov";
    license = lib.licenses.mpl20;
  };
})
