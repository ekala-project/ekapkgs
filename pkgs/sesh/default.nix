{
  lib,
  fetchFromGitHub,
  buildGoModule,
  gitMinimal,
  writableTmpDirAsHomeHook,
}:
buildGoModule (finalAttrs: {
  pname = "sesh";
  version = "2.40.0";

  nativeBuildInputs = [
    writableTmpDirAsHomeHook
  ];

  src = fetchFromGitHub {
    owner = "joshmedeski";
    repo = "sesh";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2LrVqvDY+x6Ixnu/G9V627X9pGbqXOkxZoPyh9+9TUA=";
  };

  # NOTE: prevent crash when getting vendor deps/hash
  overrideModAttrs = _: {
    preBuild = "";
  };

  preBuild = ''
    go tool mockery
  '';

  vendorHash = "sha256-sWsD5KtVewiBfAH7FNAj4F52Gj1GtIult69Wz40fFcA=";

  nativeCheckInputs = [ gitMinimal ];

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  versionCheckKeepEnvironment = [ "HOME" ];

  meta = {
    description = "Smart session manager for the terminal";
    homepage = "https://github.com/joshmedeski/sesh";
    changelog = "https://github.com/joshmedeski/sesh/releases/tag/${finalAttrs.src.rev}";
    license = lib.licenses.mit;
    mainProgram = "sesh";
  };
})
