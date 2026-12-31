{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "webdav";
  version = "6.0.3";

  src = fetchFromGitHub {
    owner = "hacdias";
    repo = "webdav";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vx/GhwZEso3J9iBuXVrh69/3No3uw+xC6zsgO0VkiY8=";
  };

  vendorHash = "sha256-ZWJFuTZSBvg5rHp2K/GyDU7vTuw1cCyJpsVs+VAnseY=";

  meta = {
    description = "Simple WebDAV server";
    homepage = "https://github.com/hacdias/webdav";
    changelog = "https://github.com/hacdias/webdav/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "webdav";
  };
})
