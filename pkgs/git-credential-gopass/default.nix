{
  lib,
  buildGoModule,
  fetchFromGitHub,
  makeWrapper,
  gopass ? null,
}:

buildGoModule (finalAttrs: {
  pname = "git-credential-gopass";
  version = "1.17.6";

  src = fetchFromGitHub {
    owner = "gopasspw";
    repo = "git-credential-gopass";
    tag = "v${finalAttrs.version}";
    hash = "sha256-iWWpYP11wLfrUTe/zC7NgdYUL/YL4eZLkw9Xm097ybk=";
  };

  vendorHash = "sha256-tLU6fGBX+7L3nAot0PTT9GkCIfCW4+zgye7YMatlhNA=";

  subPackages = [ "." ];

  nativeBuildInputs = [
    makeWrapper
  ];

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
    "-X main.commit=${finalAttrs.src.rev}"
  ];

  postFixup = lib.optionalString (gopass != null) ''
    wrapProgram $out/bin/git-credential-gopass \
      --prefix PATH : "${gopass.wrapperPath}"
  '';

  meta = {
    description = "Manage git credentials using gopass";
    homepage = "https://github.com/gopasspw/git-credential-gopass";
    changelog = "https://github.com/gopasspw/git-credential-gopass/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "git-credential-gopass";
    platforms = lib.platforms.unix;
  };
})
