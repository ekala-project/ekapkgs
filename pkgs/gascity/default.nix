{
  lib,
  buildGoModule,
  fetchFromGitHub,
  beads,
  dolt,
  gitMinimal,
  jq,
  lsof,
  makeWrapper,
  procps,
  tmux,
  testers,
  versionCheckHook,
}:

# dolt >= 2.1.0 is required for the embedded SQL server gascity drives.
assert lib.versionAtLeast dolt.version "2.1.0";

buildGoModule (finalAttrs: {
  pname = "gascity";
  version = "1.6.1";

  src = fetchFromGitHub {
    owner = "gastownhall";
    repo = "gascity";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dQfB8hYv2l4T8jiOfI7XQ6whEUiYmcoycVwgQfJRLzY=";
  };

  vendorHash = "sha256-Ce4c0IcyeiVZ/D4RIzk5OBHOn1q/Ta5anNaLXPzlnpw=";

  env.CGO_ENABLED = "0";

  nativeBuildInputs = [ makeWrapper ];

  subPackages = [ "cmd/gc" ];

  # cmd/gc's suite takes about 50 minutes and drives real bd, dolt, tmux and
  # flock processes plus host shebangs; over 160 tests fail in the sandbox.
  doCheck = false;

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
    "-X main.commit=nixpkgs"
    "-X main.date=1970-01-01T00:00:00Z"
  ];

  postInstall = ''
    wrapProgram $out/bin/gc \
      --prefix PATH : ${
        lib.makeBinPath [
          beads
          dolt
          gitMinimal
          jq
          lsof
          procps
          tmux
          # TODO(corepkgs): add flock (util-linux) to the runtime PATH
        ]
      }
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  versionCheckProgramArg = [ "version" ];

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    command = "gc version";
    version = finalAttrs.version;
  };

  meta = {
    description = "Orchestration-builder SDK for multi-agent coding workflows";
    homepage = "https://github.com/gastownhall/gascity";
    changelog = "https://github.com/gastownhall/gascity/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "gc";
    platforms = lib.platforms.unix;
  };
})
