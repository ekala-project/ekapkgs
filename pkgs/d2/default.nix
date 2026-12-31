{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
}:

buildGoModule (finalAttrs: {
  pname = "d2";
  version = "0.12.2";

  src = fetchFromGitHub {
    owner = "terrastruct";
    repo = "d2";
    tag = "v${finalAttrs.version}";
    hash = "sha256-w8pP34+NYwP89VD1k9wvKXdFzK8RI2UJApqtiXdNxio=";
  };

  vendorHash = "sha256-1G+nVpkqNmt9Pes/KH0OrFtuUnscEcHEjnsL1FD4gCw=";

  excludedPackages = [ "./e2etests" ];

  ldflags = [
    "-s"
    "-w"
    "-X oss.terrastruct.com/d2/lib/version.Version=v${finalAttrs.version}"
  ];

  nativeBuildInputs = [
    installShellFiles
  ];

  postInstall = ''
    installManPage ci/release/template/man/d2.1
  '';

  meta = {
    description = "Modern diagram scripting language that turns text to diagrams";
    mainProgram = "d2";
    homepage = "https://d2lang.com";
    license = lib.licenses.mpl20;
  };
})
