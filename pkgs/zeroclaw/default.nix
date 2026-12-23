{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  nodejs,
  fetchNpmDeps,
  npmHooks,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

let
  pname = "zeroclaw";
  version = "0.9.1";

  src = fetchFromGitHub {
    owner = "zeroclaw-labs";
    repo = "zeroclaw";
    tag = "v${version}";
    hash = "sha256-TlCqEdMa4Kkkha207Lsdi6UhvNXegHKvKmNEy4WnpC0=";
  };
in
rustPlatform.buildRustPackage (finalAttrs: {
  inherit pname version src;

  cargoHash = "sha256-jeCzc7uWIaUukUH1NZe8Ha1Kd192Y0xLtQdNcu3iCtM=";

  nativeBuildInputs = [
    nodejs
    npmHooks.npmConfigHook
  ];

  env = {
    "CARGO_TARGET_${stdenv.hostPlatform.rust.cargoEnvVarTarget}_LINKER" =
      "${stdenv.cc}/bin/${stdenv.cc.targetPrefix}cc";
  };

  npmDeps = fetchNpmDeps {
    name = "${pname}-npm-deps";
    inherit src;
    sourceRoot = "${src.name}/web";
    hash = "sha256-PimEpVjDsiDpjuBPZOvREp3cp/auCXmge4rJrRPGSuc=";
  };

  npmRoot = "web";

  # gen-api renders the gateway's OpenAPI spec and generates the TS API
  # modules the frontend imports; the gateway embeds web/dist via include_dir!.
  preBuild = ''
    cargo run --offline -p xtask --bin web -- gen-api
    npm --prefix web run build
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  meta = {
    description = "Fast, small, and fully autonomous AI assistant infrastructure";
    homepage = "https://github.com/zeroclaw-labs/zeroclaw";
    changelog = "https://github.com/zeroclaw-labs/zeroclaw/releases/tag/v${version}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    sourceProvenance = [ lib.sourceTypes.fromSource ];
    mainProgram = "zeroclaw";
    platforms = lib.platforms.unix;
  };
})
