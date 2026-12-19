{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  libpcap,
  openssl,
  alsa-lib,
  expat,
  fontconfig,
  vulkan-loader,
  libxrandr ? null,
  libxi ? null,
  libxcursor ? null,
  libx11 ? null,
  libxkbcommon ? null,
  wayland ? null,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sniffnet";
  version = "1.6.0";

  src = fetchFromGitHub {
    owner = "gyulyvgc";
    repo = "sniffnet";
    tag = "v${finalAttrs.version}";
    hash = "sha256-oYrJoMroSy/mWVlHjlsVvggc31Vr1eSEoNwVjkEZYrY=";
  };

  cargoHash = "sha256-RB4JRmqhwDkhxHMVCuehMJ3D9/9oIeHtq1RVxbAdvIk=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    libpcap
    openssl
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    expat
    fontconfig
    vulkan-loader
    libx11
    libxcursor
    libxi
    libxrandr
  ];

  # The update check queries the GitHub API; the latency tests send ICMP echo
  # requests, which the sandbox does not allow.
  checkFlags = [
    "--skip=utils::check_updates::tests::test_fetch_latest_release_from_github"
    "--skip=networking::types::latency::tests::test_measures_ipv4_loopback_latency"
    "--skip=networking::types::latency::tests::test_measures_ipv6_loopback_latency"
  ];

  postInstall = ''
    for res in $(ls resources/packaging/linux/graphics | sed -e 's/sniffnet_//g' -e 's/x.*//g'); do
      install -Dm444 resources/packaging/linux/graphics/sniffnet_''${res}x''${res}.png \
        $out/share/icons/hicolor/''${res}x''${res}/apps/sniffnet.png
    done
    install -Dm444 resources/packaging/linux/sniffnet.desktop -t $out/share/applications
    substituteInPlace $out/share/applications/sniffnet.desktop \
      --replace 'Exec=/usr/bin/sniffnet' 'Exec=sniffnet'
  '';

  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    patchelf $out/bin/sniffnet \
      --add-rpath ${
        lib.makeLibraryPath [
          vulkan-loader
          libx11
          libxkbcommon
          wayland
        ]
      }
  '';

  meta = {
    description = "Cross-platform application to monitor your network traffic with ease";
    homepage = "https://github.com/gyulyvgc/sniffnet";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "sniffnet";
    platforms = lib.platforms.unix;
  };
})
