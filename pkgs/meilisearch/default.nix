{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "meilisearch";
  version = "1.60.1";

  src = fetchFromGitHub {
    owner = "meilisearch";
    repo = "meilisearch";
    tag = "v${finalAttrs.version}";
    hash = "sha256-puxg9yo/TLypmZQ6rcC8KY9Gu+MP23g9l6MA2LUETe4=";
  };

  cargoBuildFlags = [ "--package=meilisearch" ];

  cargoHash = "sha256-gIpi7JAo+gvbvPvbF/w34UDi1MP8NXhxSk+WwvWv1pE=";

  # Default features include mini dashboard which downloads something from the internet.
  buildNoDefaultFeatures = true;

  nativeBuildInputs = [ rustPlatform.bindgenHook ];

  passthru = {
  };

  checkFlags = [
    # These download a model from the Hugging Face hub (no network in the sandbox).
    "--skip=scheduler::test_embedders::delete_embedder_with_user_provided_vectors"
    "--skip=scheduler::test_embedders::import_vectors"
    "--skip=documents::render_documents::fragment_on_document_template_embedder"
    "--skip=documents::render_documents::retrieve_document_template"
    "--skip=dumps::generate_and_import_dump_containing_vectors"
    "--skip=search::hybrid::issue_5976_missing_docs_hf"
    "--skip=search::hybrid::retrieve_vectors"
    "--skip=search::hybrid::simple_search_hf"
    "--skip=vector::huggingface::hf_bge_m3_force_cls_settings"
    "--skip=vector::settings::composite_checks"
    # These expect the language-specific tokenizers of the default
    # `all-tokenizations` feature, which buildNoDefaultFeatures leaves out.
    "--skip=search::locales::auto_infer_locales_at_search_with_attributes_to_search_on"
    "--skip=search::locales::facet_search_with_localized_attributes"
    "--skip=search::locales::force_different_locales_with_pattern"
    "--skip=search::locales::force_locales_with_pattern_nested"
    "--skip=search::locales::german_search"
    "--skip=search::locales::simple_facet_search"
    "--skip=search::locales::simple_search"
    "--skip=search::locales::swedish_search"
    "--skip=search::locales::settings_change"
  ];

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
