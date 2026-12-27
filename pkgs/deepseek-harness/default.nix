{
  lib,
  stdenv,
  bubblewrap,
  fetchFromGitHub,
  fetchPnpmDeps,
  makeBinaryWrapper,
  nodejs,
  pnpm,
  pnpmBuildHook,
  pnpmConfigHook,
}:

let
  runtimePath = lib.makeBinPath (
    [ pnpm ] ++ lib.optionals stdenv.hostPlatform.isLinux [ bubblewrap ]
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "deepseek-harness";
  version = "0.2.2-rc.3";

  strictDeps = true;

  src = fetchFromGitHub {
    owner = "deepseek-ai";
    repo = "deepseek-harness";
    tag = "dsh-v${finalAttrs.version}";
    hash = "sha256-0stwYEjQsZ3dfQbIhEN8kR1B/WxsnWDMZ84HIBDbnKg=";
  };

  # internalModules() calls node-addon-require-builtin unconditionally, but
  # its binary scan does not recognize toolchain-built Node
  # (Unsupported/no-getter), breaking every `dsh --profile …` boot. Prefer a
  # plain require under --expose-internals (which the wrapper below passes).
  patches = [
    ./expose-internals-profile-resolution.patch
  ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    inherit pnpm;
    fetcherVersion = 3;
    pnpmInstallFlags = [ "--network-concurrency=6" ];
    hash = "sha256-8gM2S5ZldUyDD6ltzSa1euXucWlElE8MYgpiFxjoi1U=";
  };

  nativeBuildInputs = [
    nodejs
    pnpmConfigHook
    pnpmBuildHook
    pnpm
    makeBinaryWrapper
  ];

  # fetchPnpmDeps checks the frozen lockfile against the registry. The offline
  # install has the verified tarballs but no registry metadata for a second check.
  env = {
    pnpm_config_trust_lockfile = "true";
    DSH_CLIENT_COMMIT_HASH = "38a6a5c965aa99ab525161efb7cc5cf1fe62fced";
    DSH_CLIENT_BUILD_PROFILE = "official";
  };

  pnpmBuildFlags = "--scope artifacts --serial";

  installPhase = ''
    runHook preInstall

    mkdir -p $out/libexec/dsh
    cp -a . $out/libexec/dsh/

    # Drop dangling symlinks from optional cross-platform packages.
    find $out/libexec/dsh/node_modules/.pnpm -xtype l -delete

    # Mirror workspace packages to the root node_modules so the loader's bare import() resolves.
    shopt -s nullglob
    store_scopes=("$out/libexec/dsh/node_modules/.pnpm/node_modules/"@*/)
    for scope in "''${store_scopes[@]}"; do
      scope_name=$(basename "$scope")
      mkdir -p "$out/libexec/dsh/node_modules/$scope_name"
      for pkg in "$scope"*; do
        # -n: do not dereference an existing symlink-to-dir
        ln -sfn "../.pnpm/node_modules/$scope_name/$(basename "$pkg")" \
          "$out/libexec/dsh/node_modules/$scope_name/$(basename "$pkg")"
      done
    done

    # --expose-internals is required by the HMR service and the loader's internal module loader
    makeBinaryWrapper ${nodejs}/bin/node $out/bin/dsh \
      --prefix PATH : ${runtimePath} \
      --add-flags "--expose-internals $out/libexec/dsh/apps/cli/lib/bin.js"

    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    export HOME=$TMPDIR
    $out/bin/dsh --version | grep -F "${finalAttrs.version}"
    runHook postInstallCheck
  '';

  passthru.ekapkgs-update.version-regex = "^dsh-v(.+)$";

  meta = {
    description = "Extensible AI agent with terminal and web interfaces";
    homepage = "https://github.com/deepseek-ai/deepseek-harness";
    license = lib.licenses.mit;
    mainProgram = "dsh";
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
