{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "meilisearch";
  version = "1.59.0-failing-embedding-filter.1";

  src = fetchFromGitHub {
    owner = "meilisearch";
    repo = "meilisearch";
    tag = "prototype-v${finalAttrs.version}";
    hash = "sha256-pW5mOrQECm5NXFCojPK4jEwPqojThsMqtNs1cJWkpNk=";
  };

  cargoBuildFlags = [ "--package=meilisearch" ];

  cargoHash = "sha256-FSZp3oHZv4JFN/qTEjlY1OXJnHJOtxRXLeEydSWRvHw=";

  # Default features include mini dashboard which downloads something from the internet.
  buildNoDefaultFeatures = true;

  nativeBuildInputs = [ rustPlatform.bindgenHook ];

  passthru = {
  };

  # Tests will try to compile with mini-dashboard features which downloads something from the internet.

  meta = {
    description = "Powerful, fast, and an easy to use search engine";
    mainProgram = "meilisearch";
    homepage = "https://docs.meilisearch.com/";
    changelog = "https://github.com/meilisearch/meilisearch/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = [
      "aarch64-linux"
      "aarch64-darwin"
      "x86_64-linux"
    ];
  };
})
