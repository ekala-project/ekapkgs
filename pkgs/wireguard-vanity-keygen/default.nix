{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule rec {
  pname = "wireguard-vanity-keygen";
  version = "1.2.0";

  src = fetchFromGitHub {
    owner = "axllent";
    repo = "wireguard-vanity-keygen";
    tag = "v${version}";
    hash = "sha256-y6uaguqg2Z20vVxXDp8dZwrK+2ZL+JI6L1sbAQ1RB/A=";
  };

  vendorHash = "sha256-Nx7Q9kP49s2jmWT/plSiUOKUyMbjVdukqyc60hfUL0w=";

  ldflags = [
    "-s"
    "-w"
    "-X main.appVersion=${version}"
  ];

  meta = {
    description = "WireGuard vanity key generator";
    homepage = "https://github.com/axllent/wireguard-vanity-keygen";
    license = lib.licenses.mit;
    mainProgram = "wireguard-vanity-keygen";
  };
}
