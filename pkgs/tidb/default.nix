{
  lib,
  buildGoModule,
  fetchFromGitHub,
  go,
}:

# TiDB's `pkg/util/hack` package aborts unless the toolchain's minor version
# matches exactly (go1.25); the default ekapkgs go (1.27) panics at startup.
buildGoModule.override { go = go.v1_25; } (finalAttrs: {
  pname = "tidb";
  version = "26.9.0";

  src = fetchFromGitHub {
    owner = "pingcap";
    repo = "tidb";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-AOnhHuULAG0b0EZcfNq4xOqDr87Q8NsYDPbDjpLWhNQ=";
  };

  vendorHash = "sha256-SLbDTjx0wrWa4UcFHjy+oUCgn63cdwNvMcGXazDyG9s=";

  ldflags = [
    "-X github.com/pingcap/tidb/pkg/parser/mysql.TiDBReleaseVersion=${finalAttrs.version}"
    "-X github.com/pingcap/tidb/pkg/util/versioninfo.TiDBEdition=Community"
  ];

  subPackages = [ "cmd/tidb-server" ];

  # TiDB's tests expect the `intest` build tag (testkit asserts it); it only
  # enables test-only code paths, so it is passed to `go test` alone.
  checkFlags = [
    "-tags=intest"
    # Asserts that setGlobalVars gives tidb_instance_plan_cache_max_mem_size
    # instance scope, which setInstanceVar no longer does at this tag.
    "-skip=^TestSetGlobalVars$"
  ];

  meta = {
    description = "Open-source, cloud-native, distributed, MySQL-Compatible database for elastic scale and real-time analytics";
    homepage = "https://pingcap.com";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
    mainProgram = "tidb-server";
  };
})
