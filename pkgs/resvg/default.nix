{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "resvg";
  version = "0.51.0";

  src = fetchFromGitHub {
    owner = "RazrFalcon";
    repo = "resvg";
    tag = "v${finalAttrs.version}";
    hash = "sha256-DrnUc538ZoUIg+Rg3v1+CMFEdW6StjdQfYC0vjNQy3k=";
  };

  cargoHash = "sha256-GWdP3R36YGZeu///XEHLuRMT6jqgH5ogWk4/tLzDJY4=";

  cargoBuildFlags = [
    "--package=resvg"
    "--package=resvg-capi"
    "--package=usvg"
  ];

  postInstall = ''
    install -Dm644 -t $out/include crates/c-api/*.h
  '';

  meta = {
    description = "SVG rendering library";
    homepage = "https://github.com/RazrFalcon/resvg";
    changelog = "https://github.com/RazrFalcon/resvg/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mpl20;
    mainProgram = "resvg";
    platforms = lib.platforms.unix;
  };
})
