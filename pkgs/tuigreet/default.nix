{
  lib,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  scdoc,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tuigreet";
  version = "0.11.2";

  src = fetchFromGitHub {
    owner = "apognu";
    repo = "tuigreet";
    tag = finalAttrs.version;
    hash = "sha256-zBuauiyIc/Z9QKFkx8m/3sro0vRy/Glrqx2gD7wtfhY=";
  };

  cargoHash = "sha256-pH2Chqa7Pl9Oj+9YcwXtK21EUvSF7rp7lmT12Vg8ud4=";

  nativeBuildInputs = [
    installShellFiles
    scdoc
  ];

  postInstall = ''
    scdoc < contrib/man/tuigreet-1.scd > tuigreet.1
    installManPage tuigreet.1
  '';

  meta = {
    description = "Graphical console greeter for greetd";
    homepage = "https://github.com/apognu/tuigreet";
    changelog = "https://github.com/apognu/tuigreet/releases/tag/${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    mainProgram = "tuigreet";
  };
})
