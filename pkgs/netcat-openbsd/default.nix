{
  lib,
  stdenv,
  fetchFromGitLab,
  pkg-config,
  quilt,
  libbsd,
  installShellFiles,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "netcat-openbsd";
  version = "1.238-1";

  src = fetchFromGitLab {
    domain = "salsa.debian.org";
    owner = "debian";
    repo = "netcat-openbsd";
    tag = "debian/${finalAttrs.version}";
    hash = "sha256-CCxPZmZlTRNcQ985zf1RVYE4m3OHTM8FFWol1g8Osjc=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    pkg-config
    quilt
    installShellFiles
  ];

  buildInputs = [ libbsd ];

  postPatch = ''
    QUILT_PATCHES=debian/patches quilt push -a
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 -t $out/bin nc
    installManPage nc.1

    runHook postInstall
  '';

  installCheckPhase = ''
    $out/bin/nc -h 2> /dev/null
  '';

  meta = {
    description = "TCP/IP swiss army knife. OpenBSD variant";
    homepage = "https://salsa.debian.org/debian/netcat-openbsd";
    license = with lib.licenses; [
      bsd2
      bsd3
    ];
    platforms = lib.platforms.unix;
    mainProgram = "nc";
    # never built on aarch64-darwin, x86_64-darwin since first introduction in nixpkgs
    broken = stdenv.hostPlatform.isDarwin;
  };
})
