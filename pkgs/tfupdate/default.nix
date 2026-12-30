{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "tfupdate";
  version = "0.11.0";

  src = fetchFromGitHub {
    owner = "minamijoyo";
    repo = "tfupdate";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-80uAt/YTL+2VxQ8Q5sZuw2J1LKd75EmPgncbUp4W8y0=";
  };

  vendorHash = "sha256-5dz76K1/sBmms1iL7dFHXg2jJwsRmDlgstiHKExBAyU=";

  # Tests start http servers which need to bind to local addresses:
  # panic: httptest: failed to listen on a port: listen tcp6 [::1]:0: bind: operation not permitted
  __darwinAllowLocalNetworking = true;

  # These tests build a zip in memory and compare its sha256 against hardcoded
  # values; newer Go compress/flate output differs, so the hashes no longer match.
  checkFlags = [
    "-skip"
    "^(TestShaSumsDataToZhHash|TestProviderIndexGetOrCreateProviderVersion|TestBuildProviderVersionFromDownload|TestProviderLockClientProviderDownload|TestValidateSHA256Sum)$"
  ];

  meta = {
    description = "Update version constraints in your Terraform configurations";
    mainProgram = "tfupdate";
    homepage = "https://github.com/minamijoyo/tfupdate";
    changelog = "https://github.com/minamijoyo/tfupdate/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
  };
})
