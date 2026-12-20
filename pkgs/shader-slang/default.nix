{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  python3,
  miniz,
  lz4,
  libxml2,
  libx11,
  glslang,
  spirv-headers,
  spirv-tools,
  unordered_dense,
  versionCheckHook,

  # Required for compiling to SPIR-V or GLSL
  withGlslang ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "shader-slang";
  version = "2026.24.2";

  src = fetchFromGitHub {
    owner = "shader-slang";
    repo = "slang";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0VXrU9qdDF8ot7FNdj78XpPjkO1mUrpiazP3TGU+7I4=";
    fetchSubmodules = true;
  };

  postPatch = ''
    # Header location has moved in glslang 15+
    substituteInPlace source/slang-glslang/slang-glslang.cpp \
      --replace-fail '"SPIRV/GlslangToSpv.h"' '"glslang/SPIRV/GlslangToSpv.h"'
  '';

  outputs = [
    "out"
    "dev"
    "doc"
  ];

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    ninja
    python3
  ];

  buildInputs = [
    miniz
    lz4
    libxml2
    unordered_dense
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libx11
  ]
  ++ lib.optionals withGlslang [
    glslang
    spirv-headers
    spirv-tools
  ];

  cmakeEntries = {
    SLANG_VERSION_NUMERIC = finalAttrs.version;
    SLANG_VERSION_FULL = "v${finalAttrs.version}-ekapkgs";
    SLANG_ENABLE_SPLIT_DEBUG_INFO = false;
    SLANG_USE_SYSTEM_MINIZ = true;
    SLANG_USE_SYSTEM_LZ4 = true;
    SLANG_USE_SYSTEM_UNORDERED_DENSE = true;
    # slang-llvm would otherwise be downloaded as a prebuilt binary
    SLANG_SLANG_LLVM_FLAVOR = "DISABLE";
    # slang-rhi (and the gfx/test/example targets built on it) downloads
    # headers and precompiled binaries for its backends
    SLANG_ENABLE_SLANG_RHI = false;
    SLANG_ENABLE_GFX = false;
    SLANG_ENABLE_TESTS = false;
    SLANG_ENABLE_EXAMPLES = false;
    SLANG_ENABLE_REPLAYER = false;
    # DXC (DirectX Shader Compiler) is not packaged
    SLANG_ENABLE_DXIL = false;
    SLANG_ENABLE_SLANG_GLSLANG = withGlslang;
  }
  // lib.optionalAttrs withGlslang {
    SLANG_USE_SYSTEM_SPIRV_HEADERS = true;
    SLANG_USE_SYSTEM_SPIRV_TOOLS = true;
    SLANG_USE_SYSTEM_GLSLANG = true;
  };

  postInstall = ''
    mkdir -p $dev/lib
    mv {$out,$dev}/lib/cmake
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgram = "${placeholder "out"}/bin/slangc";
  versionCheckProgramArg = "-v";
  doInstallCheck = true;

  meta = {
    description = "Shading language that makes it easier to build and maintain large shader codebases in a modular and extensible fashion";
    homepage = "https://github.com/shader-slang/slang";
    changelog = "https://github.com/shader-slang/slang/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      asl20
      llvm-exception
    ];
    mainProgram = "slangc";
    platforms = lib.platforms.all;
  };
})
