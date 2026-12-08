{
  lib,
  fetchFromGitHub,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "dumbpipe";
  version = "0.40.3";

  src = fetchFromGitHub {
    owner = "n0-computer";
    repo = "dumbpipe";
    tag = "v${finalAttrs.version}";
    hash = "sha256-YeHU9zOJNP/dA9/YACPupUtKf1Am5oLrBldrlCCuE14=";
  };

  cargoHash = "sha256-2Mj6ZABF0NaSKb4E4O08tqK4i+JQXJPx0+KFTr95nT8=";

  checkFlags = [
    "--skip=connect_listen_ctrlc_connect"
    "--skip=connect_listen_ctrlc_listen"
    "--skip=connect_tcp_happy"
    "--skip=unix_socket_tests::unix_socket_roundtrip"
  ];

  meta = {
    description = "Connect A to B - Send Data";
    homepage = "https://www.dumbpipe.dev/";
    license = with lib.licenses; [
      asl20
      mit
    ];
    mainProgram = "dumbpipe";
    platforms = lib.platforms.unix;
  };
})
