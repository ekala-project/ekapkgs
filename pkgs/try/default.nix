{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  ruby,
  runtimeShell,
  minitest,
  versionCheckHook,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "try";
  version = "1.10.1";

  src = fetchFromGitHub {
    owner = "tobi";
    repo = "try";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZSt6LSp0AQTbdN86lJGJPWcx6oFR63AFi4s8Vjr5a5o=";
  };

  # Shell integration and worktree commands run in the caller's shell.
  postPatch = ''
    substituteInPlace try.rb \
      --replace-fail '/usr/bin/env ruby' '${lib.getExe ruby}' \
      --replace-fail '& ruby ' '& ${lib.getExe ruby} ' \
      --replace-fail '/usr/bin/env sh' '${runtimeShell}'
  '';

  dontBuild = true;

  doCheck = true;

  nativeCheckInputs = [
    ruby
    minitest
  ];

  checkPhase = ''
    runHook preCheck
    # Keep the build log PTY out of the terminal-size fallback test.
    set -o pipefail
    MT_CPU="$NIX_BUILD_CORES" ruby -EUTF-8 -Itest \
      -e 'Dir["test/*_test.rb"].sort.each { |file| require_relative file }' </dev/null 2>&1 | cat
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 try.rb "$out/libexec/try/try.rb"
    install -Dm644 -t "$out/libexec/try/lib" lib/*.rb
    mkdir -p "$out/bin"
    ln -s ../libexec/try/try.rb "$out/bin/try"

    runHook postInstall
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  versionCheckProgramArg = "--version";
  versionCheckKeepEnvironment = [ "HOME" ];

  passthru.ekapkgs-update.version-regex = "^v([0-9]+\\.[0-9]+\\.[0-9]+)$";

  meta = {
    description = "Create and navigate dated experiment directories and Git worktrees";
    homepage = "https://github.com/tobi/try";
    license = lib.licenses.mit;
    platforms = ruby.meta.platforms;
    mainProgram = "try";
  };
})
