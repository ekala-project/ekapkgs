{
  lib,
  fetchFromGitHub,
  rustPlatform,
  installShellFiles,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "hwatch";
  version = "0.4.3";

  src = fetchFromGitHub {
    owner = "blacknon";
    repo = "hwatch";
    tag = finalAttrs.version;
    hash = "sha256-4Dgaf5UqcE/FDifoVlSWa8agf1VBrr9aJ/1NaryX3aw=";
  };

  cargoHash = "sha256-QB7+Xx7nCVXCgu333AqW2gLBz1AetlA4NAtOERSQIDk=";

  nativeBuildInputs = [ installShellFiles ];

  postInstall = ''
    for shell in bash fish zsh; do
      installShellCompletion --cmd hwatch --"$shell" <("$out/bin/hwatch" --completion "$shell")
    done
  '';

  meta = {
    description = "Modern alternative to the watch command";
    homepage = "https://github.com/blacknon/hwatch";
    changelog = "https://github.com/blacknon/hwatch/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "hwatch";
  };
})
