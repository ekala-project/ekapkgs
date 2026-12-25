{
  lib,
  stdenv,
  fetchFromGitHub,
  buildGoModule,
}:

buildGoModule (finalAttrs: {
  version = "3.1.760";
  pname = "ipsw";

  src = fetchFromGitHub {
    owner = "blacktop";
    repo = "ipsw";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Ck/YEEKtuFS5HPQ8OckKiiYYNFFC2WBPbLYjxPGJnFk=";
  };

  # These files are gated behind the ipsw_ext/sandbox build tags and import private
  # packages that are not in the source tree; `go mod vendor` considers all tags
  postPatch = ''
    rm cmd/ipsw/cmd/download/download_ipa_ext.go \
      cmd/ipsw/cmd/sb/sb_reach{,_test}.go \
      internal/diff/sandbox{,_test}.go
  '';

  vendorHash = "sha256-SWCtBabuU9Sej2yALLJccBIo2RmoNPVZ0StL0Uae7M4=";

  ldflags = [
    "-s"
    "-w"
    "-X github.com/blacktop/ipsw/cmd/ipsw/cmd.AppVersion==${finalAttrs.version}"
    "-X github.com/blacktop/ipsw/cmd/ipsw/cmd.AppBuildCommit==${finalAttrs.src.tag}"
  ];

  subPackages = [
    "cmd/ipsw"
  ];

  # Old date-based tags (`v18.x`, `v19.x`, `v20.08.x`) sort above the current `v3.x` series
  passthru.ekapkgs-update.version-regex = "^v([0-9]\\.[0-9]+\\.[0-9]+)$";

  meta = {
    description = "iOS/macOS Research Swiss Army Knife";
    homepage = "https://blacktop.github.io/ipsw";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    mainProgram = "ipsw";
  };
})
