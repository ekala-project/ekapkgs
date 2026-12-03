{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  iw,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "netscanner";
  version = "0.7.4";

  nativeBuildInputs = [ makeWrapper ];

  src = fetchFromGitHub {
    owner = "Chleba";
    repo = "netscanner";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FDBMxKdhGxmFaMbICqmGkwLo+HPyMdl5G7r1sHn7QWE=";
  };

  cargoHash = "sha256-LZwd4U+EfJYTUwfm7BfRVB5ro+N7hwQSwGm4FTStFRo=";

  postFixup = ''
    wrapProgram $out/bin/netscanner \
      --prefix PATH : "${lib.makeBinPath [ iw ]}"
  '';

  meta = {
    description = "Network scanner with features like WiFi scanning, packetdump and more";
    homepage = "https://github.com/Chleba/netscanner";
    changelog = "https://github.com/Chleba/netscanner/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "netscanner";
  };
})
