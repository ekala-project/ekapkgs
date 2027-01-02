{
  lib,
  fetchFromGitHub,
  nmap,
  perl,
  python3,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rustscan";
  version = "4.0.1";

  src = fetchFromGitHub {
    owner = "RustScan";
    repo = "RustScan";
    tag = finalAttrs.version;
    hash = "sha256-7jsrzUxCDzcmcMBNh/fU/vtHWvTehxWa5vLO7hEyeZk=";
  };

  cargoHash = "sha256-Djsje+tz1ASSTrXyg2oLO35YPbUlmC/BpIFyTyKE6og=";

  postPatch = ''
    substituteInPlace src/scripts/mod.rs \
      --replace-fail 'call_format = "nmap' 'call_format = "${nmap}/bin/nmap'
    patchShebangs fixtures/.rustscan_scripts/*
  '';

  nativeCheckInputs = [
    perl
    python3
  ];

  checkFlags = [
    # These tests require network access
    "--skip=parse_correct_host_addresses"
    "--skip=parse_hosts_file_and_incorrect_hosts"
    "--skip=resolver_args_google_dns"
    "--skip=resolver_default_cloudflare"
  ];

  meta = {
    description = "Faster Nmap Scanning with Rust";
    homepage = "https://github.com/RustScan/RustScan";
    changelog = "https://github.com/RustScan/RustScan/releases/tag/${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    mainProgram = "rustscan";
  };
})
