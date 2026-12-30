{
  lib,
  fetchFromGitHub,
  cmake,
  vulkan-headers,
  llvmPackages,
}:

let
  submodules = [
    {
      name = "dxbc";
      src = fetchFromGitHub {
        owner = "GameNative";
        repo = "dxbc";
        rev = "78ab59a8aaeb43cd1b0a5e91ba86722433a10b78";
        hash = "sha256-FXjRcXfaxrPiAM4ZUN9xHFytJ2b+pk2B1hlucIWtiUU=";
      };
    }
    {
      name = "pe-parse";
      src = fetchFromGitHub {
        owner = "trailofbits";
        repo = "pe-parse";
        rev = "31ac5966503689d5693cd9fb520bd525a8710e17";
        hash = "sha256-DMwgFvEbsAf3hm7BdfN168qlFkDcoMcdIK7FMV/QGUQ=";
      };
    }
    {
      name = "toml11";
      src = fetchFromGitHub {
        owner = "ToruNiina";
        repo = "toml11";
        rev = "be08ba2be2a964edcdb3d3e3ea8d100abc26f286";
        hash = "sha256-sgWKYxNT22nw376ttGsTdg0AMzOwp8QH3E8mx0BZJTQ=";
      };
    }
    {
      name = "volk";
      src = fetchFromGitHub {
        owner = "zeux";
        repo = "volk";
        rev = "be3dbd49bf77052665e96b6c7484af855e7e5f67";
        hash = "sha256-ZzAqQh9s8T/fqQw1zX+wgZg/NBoOmqGyf4sPB80WvZA=";
      };
    }
  ];
in
llvmPackages.stdenv.mkDerivation (finalAttrs: {
  pname = "lsfg-vk";
  version = "1.0.0";

  # The thirdparty/dxbc submodule repo (PancakeTAS/dxbc) was deleted, so the
  # submodules are fetched individually at their pinned commits, dxbc from a fork.
  src = fetchFromGitHub {
    owner = "PancakeTAS";
    repo = "lsfg-vk";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nIyVOil/gHC+5a+sH3vMlcqVhixjJaGWqXbyoh2Nqyw=";
  };

  postUnpack = ''
    ${lib.concatMapStringsSep "\n" (sub: ''
      rmdir "$sourceRoot/thirdparty/${sub.name}" 2>/dev/null || true
      cp -r --no-preserve=mode ${sub.src} "$sourceRoot/thirdparty/${sub.name}"
    '') submodules}
  '';

  postPatch = ''
    substituteInPlace VkLayer_LS_frame_generation.json \
      --replace-fail "liblsfg-vk.so" "$out/lib/liblsfg-vk.so"
  '';

  nativeBuildInputs = [
    llvmPackages.clang-tools
    llvmPackages.libllvm
    cmake
    cmake.configurePhaseHook
  ];

  buildInputs = [
    vulkan-headers
  ];

  meta = {
    description = "Vulkan layer for frame generation (Requires owning Lossless Scaling)";
    homepage = "https://github.com/PancakeTAS/lsfg-vk/";
    changelog = "https://github.com/PancakeTAS/lsfg-vk/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
})
