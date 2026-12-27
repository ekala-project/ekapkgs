# gpu-screen-recorder — GPU-accelerated screen recorder
{
  stdenv,
  lib,
  fetchgit,
  makeWrapper,
  meson,
  ninja,
  addDriverRunpath,
  pkg-config,
  libcap,
  libx11,
  libxcomposite,
  libpulseaudio,
  dbus,
  ffmpeg,
  wayland,
  wayland-scanner,
  vulkan-headers,
  pipewire,
  libdrm,
  libva,
  libglvnd,
  libxdamage,
  libxi,
  libxrandr,
  libxfixes,
  libjpeg_turbo,
  wrapperDir ? "/run/wrappers/bin",
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gpu-screen-recorder";
  version = "6.1.7";

  src = fetchgit {
    url = "https://repo.dec05eba.com/gpu-screen-recorder";
    tag = finalAttrs.version;
    hash = "sha256-mSOMCzEiD0Ha18gxEZHdQgBb63ptT1pdflSXroGOdhM=";
  };

  postPatch = ''
    substituteInPlace src/capture/v4l2.c src/image_writer.c \
      --replace-fail "libturbojpeg.so.0" "${lib.getLib libjpeg_turbo}/lib/libturbojpeg${stdenv.hostPlatform.extensions.sharedLibrary}"
  '';

  strictDeps = true;
  depsBuildBuild = [ pkg-config ];

  nativeBuildInputs = [
    pkg-config
    makeWrapper
    meson
    meson.configurePhaseHook
    ninja
    wayland-scanner
  ];

  buildInputs = [
    libcap
    libx11
    libxcomposite
    libpulseaudio
    dbus
    ffmpeg
    pipewire
    wayland
    vulkan-headers
    libdrm
    libva
    libxdamage
    libxi
    libxrandr
    libxfixes
  ];

  mesonBuildType = "release";

  mesonEntries = {
    systemd = true;
    portal = true;
    app_audio = true;
    capabilities = false;
    nvidia_suspend_fix = false;
    ffmpeg_static = false;
  };

  postInstall = ''
    mkdir $out/bin/.wrapped
    mv $out/bin/gpu-screen-recorder $out/bin/.wrapped/
    makeWrapper "$out/bin/.wrapped/gpu-screen-recorder" "$out/bin/gpu-screen-recorder" \
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          libglvnd
          addDriverRunpath.driverLink
        ]
      }" \
      --prefix PATH : "${wrapperDir}" \
      --suffix PATH : "$out/bin"
    substituteInPlace $out/lib/systemd/user/gpu-screen-recorder.service \
      --replace-fail "ExecStart=gpu-screen-recorder" "ExecStart=$out/bin/gpu-screen-recorder"
  '';

  meta = {
    description = "Screen recorder that has minimal impact on system performance by recording a window using the GPU only";
    homepage = "https://git.dec05eba.com/gpu-screen-recorder/about/";
    license = lib.licenses.gpl3Only;
    mainProgram = "gpu-screen-recorder";
    platforms = lib.platforms.linux;
  };
})
