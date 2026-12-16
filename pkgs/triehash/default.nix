{
  lib,
  stdenv,
  fetchFromGitHub,
  perlPackages,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "triehash";
  version = "0.3";

  src = fetchFromGitHub {
    owner = "julian-klode";
    repo = "triehash";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Ytn4NCwLbA+3CQbIBTT+k0LjR1pWs9rHSiWSb+L6OOI=";
  };

  nativeBuildInputs = [
    perlPackages.perl
  ];

  postPatch = ''
    patchShebangs triehash.pl
  '';

  dontConfigure = true;

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -d $out/bin $out/share/doc/triehash/ $out/share/triehash/
    install triehash.pl $out/bin/triehash
    install README.md $out/share/doc/triehash/
    cp -r tests/ $out/share/triehash/tests/

    runHook postInstall
  '';

  # Upstream also tags Debian packaging (debian/<ver>-<rev>); track only vX.Y release tags
  passthru.ekapkgs-update.version-regex = "^v([0-9.]+)$";

  meta = {
    homepage = "https://github.com/julian-klode/triehash";
    description = "Order-preserving minimal perfect hash function generator";
    license = with lib.licenses; mit;
    platforms = perlPackages.perl.meta.platforms;
    mainProgram = "triehash";
  };
})
