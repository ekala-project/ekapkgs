{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  installShellFiles,
  writableTmpDirAsHomeHook,
  gitMinimal,
  buildPackages,
  tzdata,
  bashInteractive,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "starship";
  version = "1.28.0";

  src = fetchFromGitHub {
    owner = "starship";
    repo = "starship";
    tag = "v${finalAttrs.version}";
    hash = "sha256-T9jsLabtKJlU4fJgbAyozN81iV9kUSmqFXsYXOpnqEI=";
  };

  nativeBuildInputs = [ installShellFiles ];

  buildInputs = lib.optionals (stdenv.hostPlatform.isDarwin && stdenv.hostPlatform.isAarch64) [
    writableTmpDirAsHomeHook
  ];

  env.TZDIR = "${tzdata}/share/zoneinfo";

  postInstall = ''
    presetdir=$out/share/starship/presets/
    mkdir -p $presetdir
    cp docs/public/presets/toml/*.toml $presetdir
  ''
  + lib.optionalString (stdenv.hostPlatform.emulatorAvailable buildPackages) (
    let
      emulator = stdenv.hostPlatform.emulator buildPackages;
    in
    ''
      installShellCompletion --cmd starship \
        --bash <(${emulator} $out/bin/starship completions bash) \
        --fish <(${emulator} $out/bin/starship completions fish) \
        --zsh <(${emulator} $out/bin/starship completions zsh)
    ''
  );

  cargoHash = "sha256-JaybKwuF/XlJn9kckEgcs7uYhFUrsG6a2tAC+n4PvS4=";

  nativeCheckInputs = [
    # utils::tests::bash_draws_a_prompt_as_the_terminal_is_given_it expands
    # `\[`/`\]` prompt markers, which needs a readline-enabled bash
    bashInteractive
    gitMinimal
    writableTmpDirAsHomeHook
  ];

  meta = {
    description = "Minimal, blazing fast, and extremely customizable prompt for any shell";
    homepage = "https://starship.rs";
    downloadPage = "https://github.com/starship/starship";
    changelog = "https://github.com/starship/starship/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.isc;
    mainProgram = "starship";
    platforms = lib.platforms.unix;
  };
})
