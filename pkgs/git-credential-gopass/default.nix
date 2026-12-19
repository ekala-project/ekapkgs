{
  lib,
  buildGoModule,
  fetchFromGitHub,
  makeWrapper,
  gopass ? null,
}:

buildGoModule (finalAttrs: {
  pname = "git-credential-gopass";
  version = "1.17.8";

  src = fetchFromGitHub {
    owner = "gopasspw";
    repo = "git-credential-gopass";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EQ12XKdo43CGFFgvrN1vl6GYY06NdzZNnZtcOc1aFFk=";
  };

  vendorHash = "sha256-XMWeTf4AjlTQT6H5CimurUKqL2fFtj7wi9TmqyxT5gc=";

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
