{
  lib,
  fetchFromGitHub,
  makeWrapper,
  cmake,
  pkg-config,
  sqlite,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pnpm";
  version = "12.9.0";

  src = fetchFromGitHub {
    owner = "pnpm";
    repo = "pnpm";
    tag = "v${finalAttrs.version}";
    hash = "sha256-lcs9nh9GIKfy5QYabUCj/pIpePAjLeeKBlu4UKm8zgM=";
  };

  # Pull the WebPKI fixes into the vendored dependencies as well.
  cargoPatches = [ ./12-bump-webpki.patch ];
  cargoHash = "sha256-Kyow1HuClzc8qBh1GUUaboOB28ut321hUNVSzctyKEE=";

  nativeBuildInputs = [
    cmake
    makeWrapper
    pkg-config
  ];

  buildInputs = [ sqlite ];

  postPatch = ''
    sed -i '/# >>> pnpm-managed cargo sources >>>/,/# <<< pnpm-managed cargo sources <<</d' .cargo/config.toml
  '';

  cargoBuildFlags = [ "--bin=pnpm" ];

  postInstall = ''
    makeWrapper "$out/bin/pnpm" "$out/bin/pnpx" --add-flag "dlx"
    ln -s pnpm "$out/bin/pn"
    ln -s pnpx "$out/bin/pnx"
  '';

  meta = {
    description = "Fast, disk space efficient package manager for JavaScript";
    homepage = "https://pnpm.io/";
    license = lib.licenses.mit;
    mainProgram = "pnpm";
    platforms = lib.platforms.unix;
  };
})
