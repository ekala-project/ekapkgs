{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "miniupnpc";
  version = "2.3.5";

  src = fetchFromGitHub {
    owner = "miniupnp";
    repo = "miniupnp";
    tag = "miniupnpc_${lib.replaceStrings [ "." ] [ "_" ] finalAttrs.version}";
    hash = "sha256-GbxRlYguf79AE1unfgPLGAXOgRbjL9h9h7rghyoBKc8=";
  };

  sourceRoot = "${finalAttrs.src.name}/miniupnpc";

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  cmakeEntries = {
    UPNPC_BUILD_SHARED = !stdenv.hostPlatform.isStatic;
    UPNPC_BUILD_STATIC = stdenv.hostPlatform.isStatic;
  };

  doCheck = !stdenv.hostPlatform.isFreeBSD;

  postInstall = ''
    mv $out/bin/upnpc-* $out/bin/upnpc
    mv $out/bin/upnp-listdevices-* $out/bin/upnp-listdevices
    mv $out/bin/external-ip.sh $out/bin/external-ip
    chmod +x $out/bin/external-ip
    patchShebangs $out/bin/external-ip
    substituteInPlace $out/bin/external-ip \
      --replace-fail "upnpc" $out/bin/upnpc
  '';

  __darwinAllowLocalNetworking = true;

  # The monorepo's tags also cover miniupnpd and minissdpd, and its
  # underscore-separated tags can't be mapped to dotted versions by a regex.
  # toString keeps the script in the checkout, executable and unbuilt.
  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    homepage = "https://miniupnp.tuxfamily.org/";
    description = "Client that implements the UPnP Internet Gateway Device (IGD) specification";
    platforms = with lib.platforms; linux ++ freebsd ++ darwin;
    license = lib.licenses.bsd3;
    mainProgram = "upnpc";
  };
})
