{
  lib,
  fetchFromGitHub,
  buildGoModule,
}:
buildGoModule (finalAttrs: {
  pname = "hysteria";
  version = "2.14.2";

  src = fetchFromGitHub {
    owner = "apernet";
    repo = "hysteria";
    tag = "app/v${finalAttrs.version}";
    hash = "sha256-Yu7Z/m9mC8oG6yiYCsQTi/pddMz2iYfZfLwp0pinpiA=";
  };

  vendorHash = "sha256-v5+KtGOBYk63YtaYhg2dOc9RIE2klw7fVG4EKNXSasw=";

  proxyVendor = true;

  ldflags =
    let
      cmd = "github.com/apernet/hysteria/app/cmd";
    in
    [
      "-s"
      "-w"
      "-X ${cmd}.appVersion=${finalAttrs.version}"
      "-X ${cmd}.appType=release"
    ];

  postInstall = ''
    mv $out/bin/app $out/bin/hysteria
  '';

  # Network required
  meta = {
    description = "Feature-packed proxy & relay utility optimized for lossy, unstable connections";
    homepage = "https://github.com/apernet/hysteria";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    mainProgram = "hysteria";
  };
})
