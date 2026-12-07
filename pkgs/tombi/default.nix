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

  # jiff's tests resolve the `UTC` time zone from the system database.
  preCheck = ''
    export TZDIR=${tzdata}/share/zoneinfo
  '';

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd tombi \
      --bash <($out/bin/tombi completion bash) \
      --fish <($out/bin/tombi completion fish) \
      --zsh <($out/bin/tombi completion zsh)
  '';

  nativeInstallCheckInputs = [
  ];

  doInstallCheck = true;

  meta = {
    description = "TOML Formatter / Linter / Language Server";
    homepage = "https://github.com/tombi-toml/tombi";
    license = lib.licenses.mit;
    mainProgram = "tombi";
  };
})
