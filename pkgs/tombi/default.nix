{
  stdenv,
  lib,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  tzdata,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tombi";
  version = "1.11.4";

  src = fetchFromGitHub {
    owner = "tombi-toml";
    repo = "tombi";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1cffTgZWjr4At/iaJTamncxuuzqKcoxYy1Bk0kj7KXA=";
  };

  # Tests relies on the presence of network
  cargoBuildFlags = [
    "--package"
    "tombi-cli"
  ];

  cargoHash = "sha256-eG8j+qYYKoe700ynlECITuuek466c6dCwKI+d9xXMlI=";

  postPatch = ''
    substituteInPlace Cargo.toml \
      --replace-fail 'version = "0.0.0-dev"' 'version = "${finalAttrs.version}"'
  '';

  nativeBuildInputs = [ installShellFiles ];

  # The project's tombi.toml, which the serde_tombi tests load, lists the
  # schemastore catalog both as the vendored copy and as its https URL. The
  # sandbox has no network, so keep only the vendored copy.
  # jiff's tests resolve the `UTC` time zone from the system database.
  preCheck = ''
    export TZDIR=${tzdata}/share/zoneinfo
    substituteInPlace tombi.toml \
      --replace-fail '"https://www.schemastore.org/api/json/catalog.json",' ""
  '';

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd tombi \
      --bash <($out/bin/tombi completion bash) \
      --fish <($out/bin/tombi completion fish) \
      --zsh <($out/bin/tombi completion zsh)
  '';

  checkFlags = [
    # The postPatch above replaces the 0.0.0-dev workspace version, which this
    # test expects in the dist archive names.
    "--skip=command::dist::tests::unix_targets_always_use_tar_gz"
  ]
  # These tests load the default schemastore catalog and schemas
  # (https://www.schemastore.org, json.schemastore.org) over the network, which
  # the sandbox does not have.
  ++ map (t: "--skip=${t}") [
    "cargo_lint::missing_path_dependency_severity_can_be_downgraded"
    "cargo_schema::test_deprecated_all_of_branch_disabled_does_not_report_unused_noqa"
    "cargo_schema::test_deprecated_all_of_non_deprecated_branches_disabled_reports_unused_noqa_once"
    "cargo_schema::test_deprecated_all_of_overlapping_branches_disabled_does_not_report_unused_noqa"
    "cargo_schema::test_deprecated_any_of_branch_disabled_does_not_report_unused_noqa"
    "cargo_schema::test_deprecated_any_of_non_deprecated_branch_disabled_reports_unused_noqa"
    "cargo_schema::test_deprecated_any_of_overlapping_branches_disabled_does_not_report_unused_noqa"
    "cargo_schema::test_deprecated_exact_index_override_beats_wildcard_override"
    "cargo_schema::test_deprecated_one_of_branch_disabled_does_not_report_unused_noqa"
    "cargo_schema::test_deprecated_schema_lint_level_default_config"
    "cargo_schema::test_deprecated_schema_lint_level_error"
    "cargo_schema::test_deprecated_schema_lint_level_off"
    "cargo_schema::test_deprecated_schema_lint_level_warn"
    "cargo_schema::test_deprecated_schema_override_error"
    "cargo_schema::test_deprecated_schema_override_matches_exact_tuple_index"
    "cargo_schema::test_deprecated_schema_override_message_keeps_exact_index"
    "cargo_schema::test_deprecated_schema_override_off"
    "cargo_schema::test_deprecated_sub_schema_lint_level_error"
    "cargo_schema::test_deprecation_message_emits_deprecated_warning"
    "cargo_schema::test_deprecation_message_ignored_without_deprecated"
    "cargo_schema::test_deprecation_message_text_surfaced"
    "cargo_schema::test_document_directive_strict_false_overrides_sub_schema_strict_true"
    "cargo_schema::test_document_directive_strict_overrides_schema_strict"
    "cargo_schema::test_document_directive_strict_overrides_sub_schema_strict"
    "cargo_schema::test_global_deprecated_lint_level_error"
    "cargo_schema::test_root_schema_lint_rules_propagate_to_subschema"
    "cargo_schema::test_root_schema_without_strict_falls_back_to_global_strict"
    "cargo_schema::test_schema_deprecated_lint_level_overrides_global_fallback"
    "cargo_schema::test_schema_deprecated_lint_level_overrides_global_level"
    "cargo_schema::test_schema_strict_does_not_affect_non_matching_file"
    "cargo_schema::test_schema_strict_false_for_matching_file"
    "cargo_schema::test_sub_schema_applies_under_key_rejected_by_root_schema"
    "cargo_schema::test_sub_schema_applies_under_key_warned_by_strict_root_schema"
    "cargo_schema::test_sub_schema_before_root_without_strict_falls_back_to_root_schema_strict"
    "cargo_schema::test_sub_schema_strict_does_not_affect_root_schema_outside_subtree"
    "cargo_schema::test_sub_schema_strict_false_overrides_root_schema_strict_true"
    "cargo_schema::test_sub_schema_strict_true_overrides_root_schema_strict_false"
    "cargo_schema::test_sub_schema_without_root_or_strict_falls_back_to_global_strict"
    "cargo_schema::test_sub_schema_without_strict_falls_back_to_root_schema_strict"
    "completion_edit::cargo_schema::cargo_dependencies_num_chrono_duration_dot"
    "completion_edit::cargo_schema::cargo_dependencies_num_chrono_duration_equal"
    "completion_edit::cargo_schema::cargo_dependencies_num_chrono_duration_equal_string"
    "completion_edit::cargo_schema::cargo_dependencies_num_chrono_duration_equal_string_with_comment"
    "completion_edit::cargo_schema::cargo_dependencies_num_chrono_duration_equal_version"
    "completion_edit::cargo_schema::cargo_dependencies_num_chrono_duration_equal_version_dot"
    "completion_edit::cargo_schema::cargo_dependencies_num_chrono_duration_equal_version_equal"
    "completion_edit::cargo_schema::cargo_dependencies_num_chrono_duration_equal_version_equal_string"
    "completion_edit::cargo_schema::cargo_workspace_dependencies_addr_not_nested_under_previous_key"
    "completion_labels::built_in_schema_completion_link_uses_github"
    "completion_labels::cargo_schema::cargo_dependencies_num_chrono_duration_dot"
    "completion_labels::cargo_schema::cargo_dependencies_num_chrono_duration_equal"
    "completion_labels::cargo_schema::cargo_dependencies_num_chrono_duration_equal_string"
    "completion_labels::cargo_schema::cargo_dependencies_num_chrono_duration_equal_string_with_comment"
    "completion_labels::cargo_schema::cargo_dependencies_num_chrono_duration_equal_version"
    "completion_labels::cargo_schema::cargo_dependencies_num_chrono_duration_equal_version_dot"
    "completion_labels::cargo_schema::cargo_dependencies_num_chrono_duration_equal_version_eq_string"
    "completion_labels::cargo_schema::cargo_dependencies_num_chrono_duration_equal_version_equal"
    "completion_labels::cargo_schema::cargo_dependencies_workspace_inheritance_candidate_disabled_by_extensions"
    "completion_labels::pyproject_schema::pyproject_uv_default_groups_excludes_listed_group"
    "completion_labels::pyproject_schema::pyproject_uv_default_groups_excludes_listed_group_by_normalized_name"
    "completion_labels::tombi_schema::tombi_extends_path_completion_in_subdirectory"
    "completion_labels::tombi_schema::tombi_extends_path_completion_skips_other_file_names"
    "completion_labels::tombi_schema::tombi_extends_string_path_completion_from_dot_config_project_root"
    "completion_labels::tombi_schema::tombi_files_exclude_file_completion_from_dot_config_project_root"
    "completion_labels::tombi_schema::tombi_files_include_file_completion_from_dot_config_project_root"
    "completion_labels::tombi_schema::tombi_schema_catalog_paths_file_completion_from_dot_config_project_root"
    "completion_labels::tombi_schema::tombi_schemars_path_file_completion_from_dot_config_project_root"
    "completion_labels::tombi_schema::tombi_schemas_exclude_file_completion_from_dot_config_project_root"
    "completion_labels::tombi_schema::tombi_schemas_include_file_completion_from_dot_config_project_root"
    "diagnostic::dot_config_project_root_relative_schema::product_toml_uses_schema_path_relative_to_project_root"
    "diagnostic::issue_1495_subdirectory_glob::product_toml_boolean_error"
    "diagnostic::issue_1495_subdirectory_glob::subdir_subproduct_toml_boolean_error"
    "diagnostic::issue_1566_pyproject_license_files::pyproject_license_files_has_no_false_warnings"
    "diagnostic::issue_1580_conditional_all_of::input_toml_reports_enum_error_for_invalid_conditional_branch"
    "diagnostic::issue_1581_pyproject_format_rules::pyproject_tombi_format_rules_has_no_false_warnings"
    "diagnostic::issue_1719_all_of_unevaluated_properties::first_pull_diagnostic_after_open_has_no_false_unevaluated_property"
    "diagnostic::issue_1719_all_of_unevaluated_properties::test_toml_has_no_false_unevaluated_property_error_on_open"
    "diagnostic::issue_2059_schema_strict::sub_schema_strict_false_overrides_root_schema_strict_true"
    "diagnostic::issue_2173_lsp_diagnostic_disabled::unknown_key_is_suppressed"
    "document_link_tests::cargo_schema::cargo_bin_path_links_to_target"
    "document_link_tests::cargo_schema::cargo_dependencies_serde_git"
    "document_link_tests::cargo_schema::cargo_dependencies_tombi_lsp"
    "document_link_tests::cargo_schema::cargo_dependencies_tombi_lsp_workspace_true"
    "document_link_tests::cargo_schema::cargo_feature_dependency_reference"
    "document_link_tests::cargo_schema::cargo_feature_implicit_optional_reference"
    "document_link_tests::cargo_schema::cargo_feature_local_reference"
    "document_link_tests::cargo_schema::cargo_feature_weak_and_renamed_references"
    "document_link_tests::cargo_schema::cargo_package_workspace"
    "document_link_tests::cargo_schema::cargo_root_package"
    "document_link_tests::cargo_schema::cargo_target_dependencies_with_path"
    "document_link_tests::cargo_schema::cargo_target_dependencies_with_workspace"
    "document_link_tests::cargo_schema::cargo_workspace_dependencies_serde_git"
    "document_link_tests::cargo_schema::cargo_workspace_dependencies_tombi_lsp"
    "document_link_tests::cargo_schema::cargo_workspace_renamed_local_dependency_links_to_member"
    "document_link_tests::tombi_schema::tombi_schema_catalog_path"
    "document_link_tests::tombi_schema::tombi_schema_catalog_paths"
    "document_link_tests::tombi_schema::tombi_schema_catalog_paths_local_path"
    "document_link_tests::tombi_schema::tombi_schemas_path"
    "document_link_tests::tombi_schema::tombi_schemas_remote_path"
    "get_status::issue_1548_schema_toml_version::config_toml_version_fallback"
    "get_status::issue_1548_schema_toml_version::default_toml_version_when_none_specified"
    "get_status::issue_1548_schema_toml_version::schema_toml_version_is_applied"
    "get_status::issue_1548_schema_toml_version::selected_schema_keeps_priority_after_rebuild_and_cache_refresh"
    "get_status::issue_1548_schema_toml_version::x_tombi_toml_version_from_json_schema"
    "get_status::update_config_rebuilds_schema_store::applies_strict_and_keeps_associated_schema"
    "global_schema_format_rules::test_global_schema_format_rules_disabled_keeps_schema_order_targets_unsorted"
    "global_schema_format_rules::test_schemas_format_rules_take_precedence_over_global_format_rules"
    "goto_type_definition_tests::pyproject_schema::pyproject_tool_taskipy_tasks_format"
    "hover_keys_value::built_in_schema_hover_link_uses_github"
    "hover_keys_value::cargo_schema::cargo_lints_clippy_absolute_paths_default"
    "hover_keys_value::cargo_schema::cargo_workspace_dependency_hover_metadata_disabled_by_extensions"
    "hover_keys_value::cargo_schema::cargo_workspace_dependency_hover_metadata_skips_dependency_detail_when_disabled_by_extensions"
    "hover_keys_value::pyproject_schema::pyproject_source_child_field_hover_keeps_schema_metadata"
    "hover_keys_value::pyproject_schema::pyproject_source_package_key_hover_metadata"
    "hover_keys_value::pyproject_schema::pyproject_tool_uv_constraint_dependency_hover_metadata"
    "hover_keys_value::pyproject_schema::pyproject_workspace_dependency_hover_metadata_disabled_by_extensions"
    "nagi_sql_lint::missing_member_rule_can_be_disabled"
    "nagi_sql_lint::missing_member_severity_can_be_error"
    "nagi_sql_lint::nagi_sql_extension_can_be_disabled"
    "nagi_sql_lint::nagi_sql_lint_feature_can_be_disabled"
    "non_schema::test_schema_uri"
    "other_schema::test_mise_toml"
    "prefix_items_test_schema::test_exact_index_string_subschema_applies_to_second_item"
    "prefix_items_test_schema::test_exact_index_string_subschema_does_not_apply_to_first_item"
    "prefix_items_test_schema::test_prefix_items_subschema_root_matches_exact_tuple_index"
    "pyproject_lint::dependency_group_rule_is_independent_of_extra_name_rule"
    "pyproject_lint::extra_name_rule_is_independent_of_dependency_group_rule"
    "pyproject_lint::invalid_dependency_specifier_can_be_disabled"
    "pyproject_lint::invalid_dependency_specifier_can_be_downgraded_to_warning"
    "pyproject_lint::missing_workspace_member_can_be_disabled"
    "pyproject_lint::pyproject_extension_can_be_disabled"
    "pyproject_lint::undefined_include_group_can_be_disabled"
    "references_tests::cargo_schema::cargo_references_use_references_setting_not_goto_definition"
    "references_tests::cargo_schema::server_references_setting_disables_references"
    "references_tests::nagi_sql_extension::hidden_references_setting_disables_nagi_sql_references"
    "references_tests::nagi_sql_extension::include_declaration_is_independent_of_goto_definition_setting"
    "references_tests::pyproject_schema::pyproject_references_use_references_setting_not_goto_definition"
    "reload_config_drops_embedded_resource_index"
    "schema_format_rules::test_schema_format_rules_disabled_keeps_schema_order_targets_unsorted"
    "schema_overrides::test_root_array_override_applies_inside_subschema"
    "schema_overrides::test_root_schema_override_applies_inside_subschema"
    "schema_overrides::test_schema_format_rules_disabled_can_be_overridden_by_matching_array_override"
    "schema_overrides::test_schema_format_rules_disabled_can_be_overridden_by_matching_table_override"
    "schema_overrides::test_schema_overrides_disable_table_keys_order_for_matched_target"
    "schema_overrides::test_schema_overrides_reenable_array_values_order_for_matched_target"
    "schema_overrides::test_schema_overrides_reenable_table_keys_order_for_matched_target"
    "schema_overrides::test_schema_overrides_reenable_without_explicit_order_uses_schema_default"
    "schema_overrides::test_subschema_array_override_applies_without_root_override"
    "schema_overrides::test_subschema_array_override_precedes_root_array_override"
    "schema_overrides::test_subschema_override_applies_without_root_override"
    "schema_overrides::test_subschema_override_precedes_root_schema_override"
    "schema_overrides::test_subschema_strict_is_used_for_array_order_branch_validation"
    "table_keys_order::cargo::test_cargo_lints_rust_not_sorted_when_schema_format_rules_disabled"
    "table_keys_order::cargo::test_cargo_root_comment_directive_precedes_schema_override_order"
    "table_keys_order::cargo::test_cargo_root_tables_not_sorted_when_schema_overrides_table_keys_order_disabled"
    "table_keys_order::cargo::test_cargo_root_tables_not_sorted_when_schema_table_keys_order_disabled"
    "table_keys_order::cargo::test_cargo_root_tables_sorted_by_comment_directive_when_schema_table_keys_order_disabled"
    "table_keys_order::pyproject::test_root_tables_order_with_schema_directive"
    "table_keys_order::pyproject::test_schema_directive_with_table_and_array_order_and_trailing_comment"
    "table_keys_order::pyproject::test_tool_poetry_dependencies"
    "tombi_lint::catalog_path_diagnostic_can_be_downgraded_to_warning"
    "tombi_lint::invalid_extends_are_reported_even_if_tombi_extension_is_disabled"
    "tombi_lint::missing_extends_path_can_be_turned_off"
    "tombi_lint::missing_remote_references_can_be_turned_off"
    "tombi_lint::path_diagnostic_severity_can_be_configured"
    "tombi_lint::self_extends_is_reported_even_if_the_file_does_not_exist"
    "tombi_lint::tombi_extension_can_be_disabled"
  ];

  nativeInstallCheckInputs = [
  ];

  doInstallCheck = true;

  meta = {
    description = "TOML Formatter / Linter / Language Server";
    homepage = "https://github.com/tombi-toml/tombi";
    license = lib.licenses.mit;
    mainProgram = "tombi";
    platforms = lib.platforms.unix;
  };
})
