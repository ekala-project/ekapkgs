{
  lib,
  stdenv,
  buildPackages,
  go,
  fetchFromGitHub,
  installShellFiles,
}:

# The golden tests pin manifest digests of gzip-compressed layers, and Go 1.27's
# compress/flate produces different bytes. Build with Go 1.26 (upstream's go.mod
# and CI toolchain) so the expected outputs match.
go.v1_26.buildModule (finalAttrs: {
  pname = "diffoci";
  version = "0.2.0";

  src = fetchFromGitHub {
    owner = "reproducible-containers";
    repo = "diffoci";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rQHH6fv/2zMVDmIoyIvX4Zf/VnMB73cdkw4vnmM5Mr8=";
  };

  vendorHash = "sha256-bO5hIvS8ZMsNppLzmPMQ1jl5t+8yEGzL2u0RTR/FSnU=";

  ldflags = [
    "-s"
    "-w"
    "-X=github.com/reproducible-containers/diffoci/cmd/diffoci/version.Version=v${finalAttrs.version}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall =
    let
      diffoci =
        if stdenv.buildPlatform.canExecute stdenv.hostPlatform then
          placeholder "out"
        else
          buildPackages.diffoci;
    in
    ''
      installShellCompletion --cmd diffoci \
        --bash <(${diffoci}/bin/diffoci completion bash) \
        --fish <(${diffoci}/bin/diffoci completion fish) \
        --zsh <(${diffoci}/bin/diffoci completion zsh)
    '';

  meta = {
    description = "Diff for Docker and OCI container images";
    homepage = "https://github.com/reproducible-containers/diffoci/";
    license = lib.licenses.asl20;
    mainProgram = "diffoci";
    platforms = lib.platforms.unix;
  };
})
