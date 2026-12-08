{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "ddns-go";
  version = "6.18.1";

  src = fetchFromGitHub {
    owner = "jeessy2";
    repo = "ddns-go";
    tag = "v${finalAttrs.version}";
    hash = "sha256-H6NGJrv8P11npeLRaCVlK/WIFhhUyxZ3YG6puocpjvw=";
  };

  vendorHash = "sha256-MY7ApeylUS+lyTIOBtb1dmHVpvOBYJn+QodVLnwNy5c=";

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
  };
})
