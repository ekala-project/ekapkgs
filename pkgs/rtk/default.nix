{
  git,
  curl,
  procps,
  lib,
  fetchFromGitHub,
  rustPlatform,
  makeWrapper,
  jq,
  runtimeShell,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rtk";
  version = "1.3.0";

  src = fetchFromGitHub {
    owner = "rtk-ai";
    repo = "rtk";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xLHs8+kw9hSGbenKBryCSpkLsYB5LseqBpLV/XCyAd0=";
  };

  cargoHash = "sha256-rom7Axo1S0J8mqddO3K5qZdzlyBFKTVmkzXeZzLA1qU=";

  nativeBuildInputs = [ makeWrapper ];

  postInstall = ''
    mkdir -p $out/libexec/rtk
    cp -r $src/hooks $out/libexec/rtk/hooks
    chmod -R +w $out/libexec/rtk/hooks
    find $out/libexec/rtk/hooks -name '*.sh' -exec chmod 755 {} \;
    for f in $(find $out/libexec/rtk/hooks -name '*.sh'); do
      wrapProgram "$f" \
        --prefix PATH : ${lib.makeBinPath [ jq ]}:$out/bin
    done
  '';

  # test stubs use a /usr/bin/env shebang, which does not exist in the sandbox
  preCheck = ''
    grep -rlF '#!/usr/bin/env bash' tests | xargs -r sed -i 's@#!/usr/bin/env bash@#!${runtimeShell}@'
  '';

  # run /usr/bin/printf, /bin/echo and /bin/true, which do not exist in the sandbox
  checkFlags = [
    "--skip=unix::positional_arguments_are_not_interpreted_by_a_shell"
    "--skip=unix::summary_arguments_are_not_interpreted_by_a_shell"
    "--skip=unix::a_passthrough_keeps_its_own_shell_flag"
  ];

  # tests run git, curl, kill and the jq-based hooks
  nativeCheckInputs = [
    git
    curl
    jq
    procps
  ];

  meta = {
    description = "CLI proxy that reduces LLM token consumption by 60-90% on common dev commands";
    homepage = "https://github.com/rtk-ai/rtk";
    changelog = "https://github.com/rtk-ai/rtk/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "rtk";
    platforms = lib.platforms.unix;
  };
})
