{
  lib,
  stdenv,
  fetchFromGitLab,
  meson,
  ninja,
  pkg-config,
  python3Packages,
  vulkan-headers,
  vulkan-loader,
  shaderc,
  lcms2,
  libGL,
  libx11,
  libunwind,
  libdovi,
  xxhash,
  fast-float,
  vulkanSupport ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libplacebo";
  version = "7.387.0";

  src = fetchFromGitLab {
    domain = "code.videolan.org";
    owner = "videolan";
    repo = "libplacebo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PYi21y7uAZUsbn9nqn4ZP8QB9iQ9pRvnIKdOtG0WeIw=";
  };

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    ninja
    pkg-config
    python3Packages.jinja2
    python3Packages.glad2
  ];

  buildInputs = [
    shaderc
    lcms2
    libGL
    libx11
    libunwind
    libdovi
    xxhash
    vulkan-headers
  ]
  ++ lib.optionals vulkanSupport [
    vulkan-loader
  ]
  ++ lib.optionals (!stdenv.cc.isGNU) [
    fast-float
  ];

  mesonEntries = {
    demos = false;
    vulkan-registry = "${vulkan-headers}/share/vulkan/registry/vk.xml";
  };

  mesonFeatures = {
    d3d11 = false;
    glslang = false;
    vk-proc-addr = vulkanSupport;
  };

  postPatch = ''
    substituteInPlace meson.build \
      --replace-fail 'python_env.append' '#'
  '';

  meta = {
    description = "Reusable library for GPU-accelerated video/image rendering primitives";
    longDescription = ''
      Reusable library for GPU-accelerated image/view processing primitives and
      shaders, as well a batteries-included, extensible, high-quality rendering
      pipeline (similar to mpv's vo_gpu). Supports Vulkan, OpenGL and Metal (via
      MoltenVK).
    '';
    homepage = "https://code.videolan.org/videolan/libplacebo";
    changelog = "https://code.videolan.org/videolan/libplacebo/-/tags/v${finalAttrs.version}";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.all;
  };
})
