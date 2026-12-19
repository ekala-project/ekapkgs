{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "ddns-go";
  version = "6.18.2";

  src = fetchFromGitHub {
    owner = "jeessy2";
    repo = "ddns-go";
    tag = "v${finalAttrs.version}";
    hash = "sha256-M3HyBN0X6bYHAQZEUmfigkI7P3BuxtoxMzsWU2XA7Jg=";
  };

  vendorHash = "sha256-hvyYFZA9U2TnpzlSOw31feV7BMQoJmxZkLaK9U5wCLk=";

  ldflags = [
    "-X main.version=${finalAttrs.version}"
  ];

  # TestLookupHost resolves cloudflare.com, which needs network access
  checkFlags = [ "-skip=^TestLookupHost$" ];

  meta = {
    homepage = "https://github.com/jeessy2/ddns-go";
    description = "Simple and easy to use DDNS";
    license = lib.licenses.mit;
    mainProgram = "ddns-go";
    platforms = lib.platforms.unix;
  };
})
