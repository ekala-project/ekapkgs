{
  lib,
  buildGoModule,
  fetchFromGitHub,
  libx11,
}:

buildGoModule (finalAttrs: {
  pname = "tgpt";
  version = "2.17.0";

  src = fetchFromGitHub {
    owner = "aandrew-me";
    repo = "tgpt";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6+0JtR4nN9xzvwaIX0ml6NQF/H2i+HGCORurmpyI8lk=";
  };

  vendorHash = "sha256-DgoQLgBiYaTHcpY/NscgHjUBzZ065EAdhEc3EYEAJvk=";

  buildInputs = [ libx11 ];

  ldflags = [
    "-s"
    "-w"
  ];

  preCheck = ''
    # Remove tests which need network access
    rm src/providers/koboldai/koboldai_test.go

    # Remove helper test that includes Windows-specific package manager detection tests
    # (TestDetectPackageManager for Scoop/Chocolatey fails on Linux)
    rm src/helper/helper_test.go
  '';

  meta = {
    description = "ChatGPT in terminal without needing API keys";
    homepage = "https://github.com/aandrew-me/tgpt";
    changelog = "https://github.com/aandrew-me/tgpt/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    mainProgram = "tgpt";
    platforms = lib.platforms.unix;
  };
})
