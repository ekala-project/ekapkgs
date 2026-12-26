{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  installShellFiles,
  unzip,
  cpio,
  xar,
}:

let
  inherit (stdenv.hostPlatform) system;

  platformMap = {
    x86_64-linux = {
      name = "linux_amd64";
      ext = "zip";
    };
    aarch64-linux = {
      name = "linux_arm64";
      ext = "zip";
    };
    i686-linux = {
      name = "linux_386";
      ext = "zip";
    };
    aarch64-darwin = {
      name = "apple_universal";
      ext = "pkg";
    };
  };

  platform =
    platformMap.${system} or (throw "Source for 1password-cli is not available for ${system}");

  hashes = {
    x86_64-linux = "sha256-Gk7hJPF9MGuygJFr58tRsP+JeUT3dvIRDS0ZsFtUgkw=";
    aarch64-linux = "sha256-jxYIDiqUe9xBtQwRaesCwbiiqs2loyb/vGfMODMYLEo=";
    i686-linux = "sha256-rOstGEwQP8+fUS6qOXyiZZUT5UEkWBZGgfiCoXnEbF0=";
    aarch64-darwin = "sha256-O+0PmcDcK6fZlc8JfdiImz9WCe/vsbERMAvouDYBp1w=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "1password-cli";
  version = "2.44.0";

  src = fetchurl {
    url = "https://cache.agilebits.com/dist/1P/op2/pkg/v${finalAttrs.version}/op_${platform.name}_v${finalAttrs.version}.${platform.ext}";
    hash = hashes.${system};
  };

  sourceRoot = ".";

  nativeBuildInputs = [
    installShellFiles
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    autoPatchelfHook
    unzip
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    xar
    cpio
  ];

  unpackPhase =
    if stdenv.hostPlatform.isDarwin then
      ''
        runHook preUnpack
        xar -xf "$src"
        zcat op.pkg/Payload | cpio -i
        runHook postUnpack
      ''
    else
      ''
        runHook preUnpack
        unzip "$src"
        runHook postUnpack
      '';

  installPhase = ''
    runHook preInstall
    install -D op $out/bin/op
    runHook postInstall
  '';

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    HOME=$TMPDIR
    installShellCompletion --cmd op \
      --bash <($out/bin/op completion bash) \
      --fish <($out/bin/op completion fish) \
      --zsh <($out/bin/op completion zsh)
  '';

  dontStrip = stdenv.hostPlatform.isDarwin;

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "1Password command-line tool";
    homepage = "https://developer.1password.com/docs/cli/";
    downloadPage = "https://app-updates.agilebits.com/product_history/CLI2";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.unfree;
    mainProgram = "op";
    platforms = builtins.attrNames hashes;
  };
})
