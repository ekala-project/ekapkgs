{
  buildGoModule,
  fetchFromGitHub,
  fetchzip,
  installShellFiles,
  lib,
  stdenv,
}:

let
  version = "2.10.2";
  srcHash = "sha256-yz+xrJcAlmh7AmIcykGFMnRt1Aunj5+7pZLuAqMirPE=";
  vendorHash = "sha256-fmh1iUdDWU+HrmEjfvM9ElFiW8x+5UIdikqytK1ZTEo=";
  manifestsHash = "sha256-rs4c04kZcAVdDmjbHxFO1d39iwHLfQv+Epr69HRfkd8=";

  manifests = fetchzip {
    url = "https://github.com/fluxcd/flux2/releases/download/v${version}/manifests.tar.gz";
    hash = manifestsHash;
    stripRoot = false;
  };
in

buildGoModule rec {
  pname = "fluxcd";
  inherit vendorHash version;

  src = fetchFromGitHub {
    owner = "fluxcd";
    repo = "flux2";
    tag = "v${version}";
    hash = srcHash;
  };

  postUnpack = ''
    cp -r ${manifests} $sourceRoot/cmd/flux/manifests

    # disable tests that require network access
    rm $sourceRoot/cmd/flux/create_secret_git_test.go
  '';

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X main.VERSION=${version}"
  ];

  subPackages = [ "cmd/flux" ];

  nativeBuildInputs = [ installShellFiles ];

  doInstallCheck = true;

  installCheckPhase = ''
    $out/bin/flux --version | grep ${version} > /dev/null
  '';

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    for shell in bash fish zsh; do
      installShellCompletion --cmd flux \
        --$shell <($out/bin/flux completion $shell)
    done
  '';

  meta = {
    changelog = "https://github.com/fluxcd/flux2/releases/tag/v${version}";
    description = "Open and extensible continuous delivery solution for Kubernetes";
    homepage = "https://fluxcd.io";
    license = lib.licenses.asl20;
    mainProgram = "flux";
    platforms = lib.platforms.unix;
  };
}
