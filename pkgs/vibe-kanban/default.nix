{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  unzip,
  rustPlatform,
  pnpm,
  fetchPnpmDeps,
  pnpmConfigHook,
  nodejs,
  pkg-config,
  openssl,
  libgit2,
  sqlite,
  llvmPackages,
  perl,
}:

let
  version = "0.1.48";
  tag = "v0.1.48.1796459290";

  src = fetchFromGitHub {
    owner = "BloopAI";
    repo = "vibe-kanban";
    inherit tag;
    hash = "sha256-fZTDy8wukwZYOYPHVNvEvqM1yRwZbLwz6dwIDfAeq9g=";
  };

  releaseZip = fetchurl {
    # only used to read the frontend's license key; any platform's build has it
    url = "https://github.com/BloopAI/vibe-kanban/releases/download/${tag}/linux-x64-vibe-kanban.zip";
    name = "vibe-kanban-${version}-linux-x64.zip";
    hash = "sha256-UsymdGhKKc4W67tEaRzq4gkcq0SXUa2b998C3oV6Sg0=";
  };

  frontend = stdenv.mkDerivation {
    pname = "vibe-kanban-frontend";
    inherit version src;

    nativeBuildInputs = [
      nodejs
      pnpm.v10
      pnpmConfigHook
      unzip
    ];

    pnpmDeps = fetchPnpmDeps {
      pname = "vibe-kanban-frontend";
      inherit version src;
      pnpm = pnpm.v10;
      hash = "sha256-7BvQQdqSRPZwbeMr3kQ4yWk6DPIzJ+aG/LY4NtM+BdI=";
      fetcherVersion = 3;
    };

    buildPhase = ''
      runHook preBuild
      chmod -R u+w node_modules packages 2>/dev/null || true
      patchShebangs node_modules packages 2>/dev/null || true
      for d in $PWD/node_modules/.bin $PWD/packages/*/node_modules/.bin; do export PATH="$d:$PATH"; done

      export VITE_PUBLIC_REACT_VIRTUOSO_LICENSE_KEY=$(
        unzip -p ${releaseZip} vibe-kanban \
          | grep -a -o 'licenseKey:"[^"]*"' \
          | head -1 \
          | cut -d'"' -f2
      )

      pnpm --filter @vibe/local-web build
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -r packages/local-web/dist/* $out/
      runHook postInstall
    '';
  };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "vibe-kanban";
  inherit version src;
  cargoHash = "sha256-nRmxmdzNu5f+5BElg7NhYjdtgJSPGdqdVlTOY3+pGeU=";

  cargoBuildFlags = [
    "--package"
    "server"
    "--package"
    "mcp"
    "--package"
    "review"
  ];

  nativeBuildInputs = [
    pkg-config
    llvmPackages.libclang
    perl
  ];

  buildInputs = [
    openssl
    libgit2
    sqlite
  ];

  preBuild = ''
    mkdir -p packages/local-web/dist
    cp -r ${frontend}/* packages/local-web/dist/
  '';

  env = {
    SQLX_OFFLINE = "true";
    LIBCLANG_PATH = "${llvmPackages.libclang.lib}/lib";
  };

  postInstall = ''
    mv $out/bin/server $out/bin/vibe-kanban
    mv $out/bin/review $out/bin/vibe-kanban-review
    rm -f $out/bin/generate_types
    rm -rf $out/bin/*.dSYM
  '';

  # Release tags append a build timestamp to the version (v0.1.48.1796459290,
  # formerly v0.1.44-20260424091429); remote-v* tags are a different product
  passthru.ekapkgs-update.version-regex = "^v([0-9]+\\.[0-9]+\\.[0-9]+)[-.][0-9]+$";

  meta = {
    description = "Kanban board to orchestrate AI coding agents like Claude Code, Codex, and Gemini CLI";
    homepage = "https://github.com/BloopAI/vibe-kanban";
    changelog = "https://github.com/BloopAI/vibe-kanban/releases";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.fromSource ];
    mainProgram = "vibe-kanban";
    platforms = lib.platforms.unix;
  };
})
