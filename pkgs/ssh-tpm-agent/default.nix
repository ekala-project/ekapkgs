{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  asciidoctor,
  openssl,
}:

buildGoModule (finalAttrs: {
  pname = "ssh-tpm-agent";
  version = "0.9.0";

  src = fetchFromGitHub {
    owner = "Foxboron";
    repo = "ssh-tpm-agent";
    tag = "v${finalAttrs.version}";
    hash = "sha256-BF4O/vgguTQtgIch2akOq5ZJWyB+/evBYtxfjh9HFYI=";
  };

  proxyVendor = true;

  vendorHash = "sha256-N7JuMUy5Z+HVhxsqESlBkHcHVipRYM8ncx/wR77k1fw=";

  nativeBuildInputs = [
    installShellFiles
    asciidoctor
  ];

  buildInputs = [ openssl ];

  strictDeps = true;

  # Exercise the TPM simulator and service templates. The remaining
  # integration tests require access to the Linux session keyring.
  doCheck = true;
  checkPhase = ''
    runHook preCheck
    go test ./key ./contrib ./agent
    runHook postCheck
  '';

  postInstall = ''
    make man VERSION=${finalAttrs.version}
    installManPage man/*.1
  '';

  meta = {
    description = "SSH agent with support for TPM sealed keys for public key authentication";
    homepage = "https://github.com/Foxboron/ssh-tpm-agent";
    changelog = "https://github.com/Foxboron/ssh-tpm-agent/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "ssh-tpm-agent";
  };
})
