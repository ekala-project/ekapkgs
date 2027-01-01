{
  lib,
  buildGoModule,
  fetchFromGitHub,
  unixodbc,
  icu,
  less,
  testers,
  usql,
}:

buildGoModule (finalAttrs: {
  pname = "usql";
  version = "0.22.2";

  src = fetchFromGitHub {
    owner = "xo";
    repo = "usql";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qLhJsdE8EFoVLwZWLqNp9y+aCXkbsfZuVxGhxCBp2k0=";
  };

  buildInputs = [
    unixodbc
    icu
  ];

  vendorHash = "sha256-As0pgAMwaIroXCEzd75WoTtJ7kW1uKIDU+7iCYVoktc=";

  proxyVendor = true;

  # Exclude drivers from the bad group
  # These drivers break too often and are not used.
  excludedPackages = [
    "impala"
  ];

  # These tags and flags are copied from build.sh
  tags = [
    "most"
    "sqlite_app_armor"
    "sqlite_fts5"
    "sqlite_introspect"
    "sqlite_json1"
    "sqlite_math_functions"
    "sqlite_stat4"
    "sqlite_vtable"
    "no_adodb"
  ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/xo/usql/text.CommandVersion=${finalAttrs.version}"
  ];

  # The default pager setting is "less" only when it is on PATH
  nativeCheckInputs = [ less ];

  passthru = {
    tests.version = testers.testVersion {
      inherit (finalAttrs) version;
      package = usql;
      command = "usql --version";
    };
  };

  meta = {
    description = "Universal command-line interface for SQL databases";
    homepage = "https://github.com/xo/usql";
    changelog = "https://github.com/xo/usql/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "usql";
    platforms = with lib.platforms; linux ++ darwin;
  };
})
