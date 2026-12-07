{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  pkg-config,
  makeWrapper,
  alsa-lib,
  libogg,
  libvorbis,
  flac,
  mpg123,
  ffmpeg,
  yt-dlp,
}:

buildGoModule (finalAttrs: {
  pname = "cliamp";
  version = "2.5.0";

  src = fetchFromGitHub {
    owner = "bjarneo";
    repo = "cliamp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ESxIsVzJvtgvyHKldb7wlQnfrTnavUT6/oqal4KWCs0=";
  };

  vendorHash = "sha256-pjIjLm8pnegxk5+FI9zElYKf7AHitSrc4AKMD67kOwQ=";

  env.CGO_ENABLED = "1";

  # The fake notify-send in this test dumps its environment with `env`, which
  # (coreutils 9.12) shell-quotes values containing `=`:
  # DBUS_SESSION_BUS_ADDRESS='unix:path=...'. The test then misses the
  # unquoted variable. `env -0` prints the raw values; the test only does
  # substring checks, so the NUL separators don't matter.
  postPatch = ''
    substituteInPlace luaplugin/api_notify_test.go \
      --replace-fail '\nenv > %q\n' '\nenv -0 > %q\n'
  '';

  ldflags = [
    "-s"
    "-X main.version=v${finalAttrs.version}"
  ];

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];

  buildInputs = [
    libogg
    libvorbis
    flac
    mpg123
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
  ];

  postInstall = ''
    wrapProgram $out/bin/cliamp \
      --prefix PATH : ${
        lib.makeBinPath [
          ffmpeg
          yt-dlp
        ]
      }

    install -Dm644 $src/cliamp.desktop $out/share/applications/cliamp.desktop
    install -Dm644 $src/Cliamp.png $out/share/icons/hicolor/256x256/apps/cliamp.png
  '';

  meta = {
    description = "Retro terminal music player";
    homepage = "https://github.com/bjarneo/cliamp";
    changelog = "https://github.com/bjarneo/cliamp/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "cliamp";
  };
})
