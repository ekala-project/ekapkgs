{
  lib,
  buildGoModule,
  fetchFromGitHub,
  writableTmpDirAsHomeHook,
}:

buildGoModule (finalAttrs: {
  pname = "nuclei";
  version = "3.12.0";

  src = fetchFromGitHub {
    owner = "projectdiscovery";
    repo = "nuclei";
    tag = "v${finalAttrs.version}";
    hash = "sha256-VN4GJQX4oobGbAtsV23QkYzzir9zFKvnjgtGgkcWbpY=";
  };

  vendorHash = "sha256-C45oDJvqMA+QvlG7sXfSkRQ0REpv+gP9zzbKdt9vQ3s=";

  proxyVendor = true; # hash mismatch between Linux and Darwin

  subPackages = [ "cmd/nuclei/" ];

  # Tests create config and state directories under HOME
  nativeCheckInputs = [ writableTmpDirAsHomeHook ];

  # Scans with the nuclei-templates repository, which is downloaded at runtime
  checkFlags = [ "-skip=^TestCLIRunnerGoroutineLeak$" ];

  ldflags = [
    "-w"
    "-s"
  ];

  # Test files are not part of the release tarball

  meta = {
    description = "Tool for configurable targeted scanning";
    longDescription = ''
      Nuclei is used to send requests across targets based on a template
      leading to zero false positives and providing effective scanning
      for known paths. Main use cases for nuclei are during initial
      reconnaissance phase to quickly check for low hanging fruits or
      CVEs across targets that are known and easily detectable.
    '';
    homepage = "https://github.com/projectdiscovery/nuclei";
    changelog = "https://github.com/projectdiscovery/nuclei/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    mainProgram = "nuclei";
  };
})
