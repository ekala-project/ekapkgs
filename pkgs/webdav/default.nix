{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "webdav";
  version = "5.18.0";

  src = fetchFromGitHub {
    owner = "hacdias";
    repo = "webdav";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sG3q81B9Nj6dcCDWUiHG1f0k35Of5jcnTyKPMIWBCJE=";
  };

  vendorHash = "sha256-j6SnaYOloE7l684DI9KyqPASbOuvq7DJN8IYNmm9GNg=";

  meta = {
    description = "Simple WebDAV server";
    homepage = "https://github.com/hacdias/webdav";
    changelog = "https://github.com/hacdias/webdav/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "webdav";
    platforms = lib.platforms.unix;
  };
})
