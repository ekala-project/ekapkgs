{
  lib,
  fetchFromGitHub,
  gitMinimal,
  mkLibretroCore,
}:

mkLibretroCore (finalAttrs: {
  core = "gearcoleco";
  version = "1.8.1";

  src = fetchFromGitHub {
    name = "source";
    owner = "drhelius";
    repo = "Gearcoleco";
    tag = finalAttrs.version;
    hash = "sha256-0/vTbf9ELoBv1A2bwAb6G0jxpx/AhNucVsA9JiKH0vA=";
  };

  sourceRoot = "source/platforms/libretro";
  makefile = "Makefile";

  extraNativeBuildInputs = [ gitMinimal ];

  # The libretro Makefile writes object files outside sourceRoot.
  postPatch = ''
    chmod -R u+w ../../src ../shared/dependencies/miniz
  '';

  meta = {
    description = "ColecoVision emulator core for libretro";
    homepage = "https://github.com/drhelius/Gearcoleco";
    license = lib.licenses.gpl3Only;
  };
})
