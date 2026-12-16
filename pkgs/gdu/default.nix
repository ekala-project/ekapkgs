{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
}:

buildGoModule (finalAttrs: {
  pname = "gdu";
  version = "6.0.0";

  src = fetchFromGitHub {
    owner = "dundee";
    repo = "gdu";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xwufYmJ1qNyGBABF8eByd3h8HpKHQnFkBkQsBRjfH+4=";
  };

  vendorHash = "sha256-3pUuP5hID3ifmaxj6ooFLMhJuRZq46c8p4dKActqVy0=";

  nativeBuildInputs = [ installShellFiles ];

  ldflags = [
    "-s"
    "-w"
    "-X=github.com/dundee/gdu/v${lib.versions.major finalAttrs.version}/build.Version=${finalAttrs.version}"
  ];

  postPatch = ''
    substituteInPlace cmd/gdu/app/app_test.go \
      --replace-fail "development" "${finalAttrs.version}"
  '';

  postInstall = ''
    installManPage gdu.1
  '';

  meta = {
    description = "Disk usage analyzer with console interface";
    homepage = "https://github.com/dundee/gdu";
    changelog = "https://github.com/dundee/gdu/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "gdu";
  };
})
