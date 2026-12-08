{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "restic-rest-server";
  version = "0.15.0";

  src = fetchFromGitHub {
    owner = "restic";
    repo = "rest-server";
    tag = "v${finalAttrs.version}";
    hash = "sha256-J76xWPRpozNQl4JH5JowzSnEb040BnjJ6VuIUfUwdnw=";
  };

  vendorHash = "sha256-nUVpHvnc6pIYkTBt1AOcssHPz9m8UoofxIiLC4m2k/0=";

  meta = {
    changelog = "https://github.com/restic/rest-server/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    description = "High performance HTTP server that implements restic's REST backend API";
    mainProgram = "rest-server";
    homepage = "https://github.com/restic/rest-server";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.unix;
  };
})
