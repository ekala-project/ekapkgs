{
  lib,
  fetchFromGitHub,
  buildGoModule,
  coreutils,
  make,
  runtimeShellPackage,
  gitMinimal,
}:

buildGoModule (finalAttrs: {
  pname = "snip";
  version = "0.27.0";

  src = fetchFromGitHub {
    owner = "edouard-claude";
    repo = "snip";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ClyXBMGc1tQa7wAA4k9ysTmBmIcoDdyhO3f+SQKYnt8=";
  };

  vendorHash = "sha256-gfCZn2B4o4nz/NL8QIrl76yUc4g66RDCr1RVlGsI9rk=";

  nativeCheckInputs = [ gitMinimal ];

  # The source-install test runs its scripts with PATH limited to FHS dirs;
  # make (which looks up sh on PATH) runs under that PATH too
  postPatch = ''
    substituteInPlace tests/source-install/test.sh \
      --replace-fail 'test_path="$fake_bin:/usr/bin:/bin"' 'test_path="$fake_bin:${
        lib.makeBinPath [
          coreutils
          make
          runtimeShellPackage
        ]
      }"'
  '';

  ldflags = [
    "-s"
    "-w"
  ];

  meta = {
    description = "CLI proxy that reduces LLM token consumption by filtering verbose shell output";
    homepage = "https://github.com/edouard-claude/snip";
    changelog = "https://github.com/edouard-claude/snip/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "snip";
    platforms = lib.platforms.unix;
  };
})
