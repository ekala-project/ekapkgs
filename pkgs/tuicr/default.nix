{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  libgit2,
  git,
  procps,
  writableTmpDirAsHomeHook,
  testers,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tuicr";
  version = "0.32.0";

  src = fetchFromGitHub {
    owner = "agavra";
    repo = "tuicr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-up8H4YDc+IDfdeSHzu+shz/TopuWBNGd3aAtrjj/VJc=";
  };

  cargoHash = "sha256-9jWTp8sU3U6W3jpDLnx+ExtRu+htmZ7TFFAyybT4aU0=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ libgit2 ];

  # Many tests create scratch repositories with the git CLI; a clipboard
  # timeout test checks with `ps` that the command's children were killed
  nativeCheckInputs = [
    git
    procps
    writableTmpDirAsHomeHook
  ];

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    version = finalAttrs.version;
  };

  meta = {
    description = "Review AI-generated diffs like a GitHub pull request, right from your terminal";
    homepage = "https://github.com/agavra/tuicr";
    changelog = "https://github.com/agavra/tuicr/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "tuicr";
    platforms = lib.platforms.unix;
  };
})
