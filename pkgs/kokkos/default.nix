{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  python3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "kokkos";
  version = "5.3.1";

  src = fetchFromGitHub {
    owner = "kokkos";
    repo = "kokkos";
    tag = finalAttrs.version;
    hash = "sha256-e7g8bmNOdXws634g0eT9cEfJ+sHHQttE+Oy+skUI6H0=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    python3
  ];

  cmakeEntries = {
    Kokkos_ENABLE_TESTS = true;
  };

  postPatch = ''
    patchShebangs .
  '';

  doCheck = true;

  meta = {
    description = "C++ Performance Portability Programming EcoSystem";
    homepage = "https://github.com/kokkos/kokkos";
    changelog = "https://github.com/kokkos/kokkos/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = with lib.licenses; [
      asl20
      llvm-exception
    ];
    platforms = lib.platforms.unix;
    broken = stdenv.hostPlatform.isDarwin;
  };
})
