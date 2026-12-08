{
  git,
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule rec {
  pname = "docker-buildx";
  version = "0.39.1";

  src = fetchFromGitHub {
    owner = "docker";
    repo = "buildx";
    tag = "v${version}";
    hash = "sha256-IAPiRh+1/YvJFFmO+v3g9BmBH/nR9tA8AiCPnQifRhg=";
  };

  vendorHash = null;

  ldflags = [
    "-w"
    "-s"
    "-X github.com/docker/buildx/version.Package=github.com/docker/buildx"
    "-X github.com/docker/buildx/version.Version=v${version}"
  ];

  installPhase = ''
    runHook preInstall
    install -D $GOPATH/bin/buildx $out/libexec/docker/cli-plugins/docker-buildx

    mkdir -p $out/bin
    ln -s $out/libexec/docker/cli-plugins/docker-buildx $out/bin/docker-buildx
    runHook postInstall
  '';

  # tests run git
  nativeCheckInputs = [ git ];

  # integration tests that need BuildKit workers
  excludedPackages = [ "tests" ];

  # clones from github.com
  checkFlags = [ "-skip=^TestGitRemoteURL$" ];

  meta = {
    description = "Docker CLI plugin for extended build capabilities with BuildKit";
    mainProgram = "docker-buildx";
    homepage = "https://github.com/docker/buildx";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
  };
}
