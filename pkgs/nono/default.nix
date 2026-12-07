{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  cacert,
  coreutils,
  dbus,
  gitMinimal,
  pkg-config,
  testers,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nono";
  version = "0.83.0";

  src = fetchFromGitHub {
    owner = "nolabs-ai";
    repo = "nono";
    tag = "v${finalAttrs.version}";
    hash = "sha256-YSCMlB8Nnas+yk7hNN7FOs/yy3BCAR1jlV2y6yvyZT4=";
  };

  cargoHash = "sha256-2qkodJHG7quyeenznJ95az9ieDzrJ8VHXwycNfQbFjE=";

  # `if let` guards in match arms require Rust >= 1.95; rewrite the single use
  # until nixpkgs ships a new enough rustc.
  patches = [ ./no-if-let-guard.patch ];

  # Tests write shell scripts calling /usr/bin/touch, which the sandbox lacks
  postPatch = ''
    substituteInPlace \
      crates/nono/src/keystore.rs \
      crates/nono-cli/src/proxy_runtime.rs \
      crates/nono-cli/src/tool-sandbox/policy.rs \
      crates/nono-cli/src/sandbox_prepare.rs \
      crates/nono-cli/src/url_open.rs \
      crates/nono-cli/tests/managed_policy.rs \
      --replace-fail /usr/bin/touch ${lib.getExe' coreutils "touch"}
  '';

  # keyring uses sync-secret-service (dbus) on Linux, apple-native on Darwin.
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ dbus ];

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ pkg-config ];

  # Tests create git repositories and load the native TLS roots
  nativeCheckInputs = [
    cacert
    gitMinimal
  ];

  preCheck = ''
    export HOME=$(mktemp -d)
  '';

  # Unit tests, plus the integration tests that don't drive a real sandbox.
  # The other integration tests under crates/nono-cli/tests run nono against
  # /bin and /usr/bin binaries with Landlock and user/mount/network namespaces,
  # none of which the build sandbox provides.
  cargoTestFlags = [
    "--lib"
    "--bins"
  ]
  ++ lib.concatMap (t: [ "--test=${t}" ]) [
    "capability_manifest_schema"
    "config_flag"
    "deny_overlap_run"
    "env_vars"
    "login_cli"
    "manifest_types"
    "profile_cli"
    "profile_cmd"
    "rollback_run"
    "schema_shape"
    "socket_access_run"
    "spiffe_integration"
    "spiffe_run"
    "url_open_integration"
    "why_socket"
  ];

  checkFlags = map (t: "--skip=${t}") [
    # restrict_execute(["/usr/bin"]) fails: the sandbox has no /usr/bin
    "sandbox::linux::tests::test_restrict_execute_does_not_break_rename_into_new_subdir"
    # run in isolated child processes needing namespaces, a pty and cgroups
    "exec_strategy::clone_files::tests::"
    # helper commands at FHS paths (/bin/echo, /bin/true, /usr/bin/env)
    "proxy_command::tests::profile_credential_provider_and_route_carry_through"
    "proxy_runtime::oauth_store::tests::command_uses_existing_provider_envelope_and_validates_operation"
    "proxy_runtime::tests::capture_helper_with_"
    "proxy_runtime::tests::proxy_credential_capture_"
    "proxy_runtime::tests::supervisor_credential_source_timeout_collects_and_unregisters_helper"
    "tool_sandbox::linux::tests::outer_exec_gate_"
    # joins a network namespace
    "tool_sandbox::linux::tests::session_netns_join_runs_the_command_in_that_namespace"
    # setting the setuid bit is not permitted in the sandbox
    "wiring::tests::write_file_atomic_strips_setuid_bit"
    # colored output depends on terminal state shared with other tests
    "migration::tests::install_prompt_omits_legacy_first_time_guidance"
  ];

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    version = finalAttrs.version;
  };

  meta = {
    description = "Kernel-enforced agent sandbox with capability-based isolation and secure key management";
    homepage = "https://nono.sh/";
    changelog = "https://github.com/nolabs-ai/nono/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "nono";
    platforms = lib.platforms.unix;
  };
})
