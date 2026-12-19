{
  buildGoModule,
  fetchFromGitHub,
  lib,
}:

buildGoModule (finalAttrs: {
  pname = "kubectl-cnpg";
  version = "1.31.0";

  src = fetchFromGitHub {
    owner = "cloudnative-pg";
    repo = "cloudnative-pg";
    tag = "v${finalAttrs.version}";
    hash = "sha256-28Xnq+a7RQGkmU2PvNOTqp8Hqksml6fTP5FRTASgIAs=";
  };

  vendorHash = "sha256-Ig19o0lgZC0CKdtUl0E0k/tyvlX5KQkfY6ZOEEgNJP0=";

  subPackages = [ "cmd/kubectl-cnpg" ];

  meta = {
    homepage = "https://cloudnative-pg.io/";
    description = "Plugin for kubectl to manage a CloudNativePG cluster in Kubernetes";
    mainProgram = "kubectl-cnpg";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
  };
})
