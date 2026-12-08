{
  lib,
  rustPlatform,
  fetchFromGitHub,
  bash,
  git,
  pkg-config,
  less,
  installShellFiles,
  makeWrapper,
  zlib,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "bat";
  version = "0.27.0";

  src = fetchFromGitHub {
    owner = "sharkdp";
    repo = "bat";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dluJZMmz7aQTp0OQTBwoCoTn7Bd/D+CoIqlaLl9rrss=";
  };

  cargoHash = "sha256-GWafeaone1k8EB+6s6HutVIAC4E1odc+5qRYZuaEopA=";

  nativeBuildInputs = [
    pkg-config
    installShellFiles
    makeWrapper
  ];

  buildInputs = [
    zlib
  ];

  nativeCheckInputs = [
    # The integration tests' mocked pagers are bash scripts
    bash
    # src/diff.rs tests create git repositories
    git
  ];

  # ...through #!/usr/bin/env, which the sandbox lacks
  preCheck = ''
    patchShebangs --build tests/mocked-pagers
  '';

  postInstall = ''
    installManPage $releaseDir/build/bat-*/out/assets/manual/bat.1
    installShellCompletion $releaseDir/build/bat-*/out/assets/completions/bat.{bash,fish,zsh}
  '';

  postFixup = ''
    wrapProgram "$out/bin/bat" \
      --prefix PATH : "${lib.makeBinPath [ less ]}"
  '';

  checkFlags = [
    "--skip=alias_pager_disable_long_overrides_short"
    "--skip=config_read_arguments_from_file"
    "--skip=env_var_bat_paging"
    "--skip=pager_arg_override_env_noconfig"
    "--skip=pager_arg_override_env_withconfig"
    "--skip=pager_basic"
    "--skip=pager_basic_arg"
    "--skip=pager_env_bat_pager_override_config"
    "--skip=pager_env_pager_nooverride_config"
    "--skip=pager_more"
    "--skip=pager_most"
    "--skip=pager_overwrite"
    "--skip=file_with_invalid_utf8_filename"
  ];

  meta = {
    description = "Cat(1) clone with syntax highlighting and Git integration";
    homepage = "https://github.com/sharkdp/bat";
    changelog = "https://github.com/sharkdp/bat/raw/v${finalAttrs.version}/CHANGELOG.md";
    license = with lib.licenses; [
      asl20
      mit
    ];
    mainProgram = "bat";
    platforms = lib.platforms.unix;
  };
})
