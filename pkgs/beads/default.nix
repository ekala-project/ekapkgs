{
  lib,
  buildGoModule,
  fetchFromGitHub,
  dolt,
  icu,
  makeWrapper,
  pkg-config,
  testers,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "beads";
  version = "1.5.1";

  src = fetchFromGitHub {
    owner = "gastownhall";
    repo = "beads";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6MNgKLCR7ZnjXnAw8qFyAM1aFHW0t4PjXDx9QGQNnMQ=";
  };

  vendorHash = "sha256-hXWN6pCUIM1uw7Cvvzi73EArG071YOSyTmB7qVF+qpw=";

  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ];

  buildInputs = [ icu ];

  # go-icu-regex's cgo directives use raw -licui18n etc. with no
  # `#cgo pkg-config:` line, so pass the icu include and library paths
  # explicitly. pkg-config stays for the other cgo dependencies.
  env = {
    CGO_ENABLED = "1";
    CGO_CFLAGS = "-I${lib.getDev icu}/include";
    CGO_CXXFLAGS = "-I${lib.getDev icu}/include";
    CGO_LDFLAGS = "-L${lib.getLib icu}/lib";
  };

  subPackages = [ "cmd/bd" ];

  postInstall = ''
    wrapProgram $out/bin/bd \
      --prefix PATH : ${lib.makeBinPath [ dolt ]}
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    version = finalAttrs.version;
  };

  meta = {
    description = "Distributed issue tracker designed for AI-supervised coding workflows";
    homepage = "https://github.com/gastownhall/beads";
    changelog = "https://github.com/gastownhall/beads/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "bd";
    platforms = lib.platforms.unix;
  };
})
