{
  lib,
  buildGoModule,
  fetchFromGitHub,
  libpcap,
}:

buildGoModule (finalAttrs: {
  pname = "naabu";
  version = "2.8.0";

  src = fetchFromGitHub {
    owner = "projectdiscovery";
    repo = "naabu";
    tag = "v${finalAttrs.version}";
    hash = "sha256-BAfO77rb6ZfQToROFUXJhswr8Dc3IGoNEKhn8Guviw4=";
  };

  vendorHash = "sha256-6+sc50iJ+ym0b5otiAXPvAORrD5RPztmY13+7dsq7uU=";

  buildInputs = [ libpcap ];

  subPackages = [ "cmd/naabu/" ];

  ldflags = [
    "-w"
    "-s"
  ];

  meta = {
    description = "Fast SYN/CONNECT port scanner";
    longDescription = ''
      Naabu is a port scanning tool written in Go that allows you to enumerate
      valid ports for hosts in a fast and reliable manner. It is a really simple
      tool that does fast SYN/CONNECT scans on the host/list of hosts and lists
      all ports that return a reply.
    '';
    homepage = "https://github.com/projectdiscovery/naabu";
    changelog = "https://github.com/projectdiscovery/naabu/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "naabu";
    platforms = lib.platforms.unix;
  };
})
