{
  lib,
  rustPlatform,
  fetchFromGitHub,
  cmake,
  pkg-config,
  clang,
  llvmPackages,
  gitMinimal,
  makeWrapper,
  alsa-lib,
  oniguruma,
  openssl,
  sqlite,
  testers,
  wtype,
  dotool,
  wl-clipboard,
  ydotool,
  xdotool,
  xclip,
  libnotify,
  pciutils,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "voxtype";
  version = "1.4.1";

  src = fetchFromGitHub {
    owner = "peteonrails";
    repo = "voxtype";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kT6LTZc/UFYao1e7JVt/nrA9DA3RxBj+qm+WSIW/jEg=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    # The (optional, unused here) openvino-sys git dependency drags in the
    # OpenVINO submodules. ittapi has a `c-library -> ../../` symlink in there
    # that sends the vendoring copy into an endless recursion. The crate only
    # packages the C headers, so thirdparty is safe to drop.
    postBuild = ''
      rm -r $out/git/*/crates/openvino-sys/upstream/thirdparty
    '';
    hash = "sha256-sJTnDpBkjRR3HUwVr3nOMM1dBEyTu2u48J/SidszXIs=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
    clang
    gitMinimal # whisper.cpp cmake invokes git
    makeWrapper
  ];

  buildInputs = [
    alsa-lib
    oniguruma
    openssl
    sqlite
  ];

  env = {
    # whisper-rs runs bindgen against whisper.cpp headers.
    LIBCLANG_PATH = "${llvmPackages.libclang.lib}/lib";
    LIBSQLITE3_SYS_USE_PKG_CONFIG = "1";
    RUSTONIG_SYSTEM_LIBONIG = "1";
  };

  preBuild = ''
    export CMAKE_BUILD_PARALLEL_LEVEL=$NIX_BUILD_CORES
  '';

  # Audio/voice tests need hardware and downloaded models.

  postInstall = ''
    install -Dm644 packaging/completions/voxtype.bash \
      $out/share/bash-completion/completions/voxtype
    install -Dm644 packaging/completions/voxtype.zsh \
      $out/share/zsh/site-functions/_voxtype
    install -Dm644 packaging/completions/voxtype.fish \
      $out/share/fish/vendor_completions.d/voxtype.fish

    install -Dm644 config/default.toml \
      $out/share/voxtype/default-config.toml

    wrapProgram $out/bin/voxtype \
      --prefix PATH : ${
        lib.makeBinPath [
          wtype
          dotool
          wl-clipboard
          ydotool
          xdotool
          xclip
          libnotify
          pciutils
        ]
      }
  '';

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    version = finalAttrs.version;
  };

  meta = {
    description = "Push-to-talk voice-to-text for Wayland";
    homepage = "https://voxtype.io";
    changelog = "https://github.com/peteonrails/voxtype/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "voxtype";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
