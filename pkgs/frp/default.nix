{
  buildGoModule,
  lib,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "frp";
  version = "0.73.0";

  src = fetchFromGitHub {
    owner = "fatedier";
    repo = "frp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6HSjyZ1xaMOu1aoh247zdx2wEaDWGoeyWSPa97E0Grc=";
  };

  vendorHash = "sha256-8GV6nGJaBnw3pUKHbbVZYYIbtDzGpCwZiOWIFHVF87g=";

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
  };
})
