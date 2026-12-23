{
  lib,
  fetchFromGitHub,
  buildGoModule,
  lowdown-unsandboxed,
}:

buildGoModule (finalAttrs: {
  pname = "certspotter";
  version = "0.26.4";

  src = fetchFromGitHub {
    owner = "SSLMate";
    repo = "certspotter";
    tag = "v${finalAttrs.version}";
    hash = "sha256-f/13pjuDGGVY6mCsOXTfEAKptEg6rsxc+KzAv4dfY8c=";
  };

  vendorHash = "sha256-rquHgbihfsILBwA1Q1dnaNJDimig24PSgCzQaDskmqA=";

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${finalAttrs.version}"
    "-X main.Source=software.sslmate.com/src/certspotter"
  ];

  checkFlags = [
    "-skip=TestParseFromURL" # requires network access
  ];

  nativeBuildInputs = [ lowdown-unsandboxed ];

  postInstall = ''
    cd man
    make
    mkdir -p $out/share/man/man8
    mv *.8 $out/share/man/man8
  '';

  meta = {
    description = "Certificate Transparency Log Monitor";
    homepage = "https://github.com/SSLMate/certspotter";
    changelog = "https://github.com/SSLMate/certspotter/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mpl20;
    mainProgram = "certspotter";
  };
})
