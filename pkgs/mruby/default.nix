{
  lib,
  stdenv,
  ruby,
  rake,
  fetchFromGitHub,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mruby";
  version = "4.1.1";

  src = fetchFromGitHub {
    owner = "mruby";
    repo = "mruby";
    tag = finalAttrs.version;
    hash = "sha256-GB0imcxQYbIdB8q2PaS6Bo6NC7eAwdxnZvY446qOOpo=";
    fetchSubmodules = true;
  };

  nativeBuildInputs = [ rake ];

  nativeCheckInputs = [ ruby ];

  # Necessary so it uses `gcc` instead of `ld` for linking.
  # https://github.com/mruby/mruby/blob/e502fd88b988b0a8d9f31b928eb322eae269c45a/tasks/toolchains/gcc.rake#L30
  preBuild = "unset LD";

  installPhase = ''
    mkdir $out
    cp -R include build/host/{bin,lib} $out
  '';

  doCheck = true;

  checkTarget = "test";

  passthru.tests = {
    version = testers.testVersion {
      package = finalAttrs.finalPackage;
    };
  };

  meta = {
    description = "Embeddable implementation of the Ruby language";
    homepage = "https://mruby.org";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    mainProgram = "mruby";
    broken = stdenv.hostPlatform.isDarwin;
  };
})
