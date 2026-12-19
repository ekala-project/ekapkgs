{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  gitMinimal,
}:

buildGoModule (finalAttrs: {
  pname = "kompose";
  version = "1.39.0";

  src = fetchFromGitHub {
    owner = "kubernetes";
    repo = "kompose";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gpgHs8LQv4tuuCbw4vyL9kW9w9m/+oAAI7to3q6coRI=";
  };

  vendorHash = "sha256-ONbHHO0+g5bEYhmCuVsS17+zTEEbbekPSVWpp9tNjDw=";

  nativeBuildInputs = [
    installShellFiles
    gitMinimal
  ];

  ldflags = [
    "-s"
    "-w"
  ];

  checkFlags = [ "-short" ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd ${finalAttrs.meta.mainProgram} \
      --bash <($out/bin/${finalAttrs.meta.mainProgram} completion bash) \
      --zsh <($out/bin/${finalAttrs.meta.mainProgram} completion zsh) \
      --fish <($out/bin/${finalAttrs.meta.mainProgram} completion fish)
  '';

  meta = {
    description = "Tool to help users who are familiar with docker-compose move to Kubernetes";
    mainProgram = "kompose";
    homepage = "https://kompose.io";
    changelog = "https://github.com/kubernetes/kompose/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
  };
})
