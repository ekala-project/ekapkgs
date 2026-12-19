{
  buildGoModule,
  lib,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "frp";
  version = "0.72.1";

  src = fetchFromGitHub {
    owner = "fatedier";
    repo = "frp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rvbvOP2IS8RJt0WAo/9P19Ag24cqqa78CJuN7j8U0YE=";
  };

  vendorHash = "sha256-DObg7S9J0gYoKkOyleYpq0eWNlays6d1vJtpC0BxI8A=";

  preBuild = ''
    mkdir -p web/frpc/dist web/frps/dist
    echo '<!DOCTYPE html><html></html>' > web/frpc/dist/index.html
    echo '<!DOCTYPE html><html></html>' > web/frps/dist/index.html
  '';

  subPackages = [
    "cmd/frpc"
    "cmd/frps"
  ];

  meta = {
    description = "Fast reverse proxy";
    homepage = "https://github.com/fatedier/frp";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
  };
})
