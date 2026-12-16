{
  lib,
  stdenv,
  fetchFromGitHub,
  bison,
  flex,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fbset";
  version = "2.1";

  src = fetchFromGitHub {
    owner = "sudipm-mukherjee";
    repo = "fbset";
    tag = "debian/${finalAttrs.version}-33";
    hash = "sha256-nwWkQAA5+v5A8AmKg77mrSq2pXeSivxd0r7JyoBrs9A=";
  };

  nativeBuildInputs = [
    bison
    flex
  ];

  makeFlags = [ "CC=${stdenv.cc.targetPrefix}cc" ];

  installFlags = [ "DESTDIR=$(out)" ];

  # This is Debian's packaging repo: `debian/2.1-N` tags are packaging revisions of
  # fbset 2.1, so only track the `upstream/X.Y` tags
  passthru.ekapkgs-update.version-regex = "^upstream/([0-9]+\\.[0-9]+(?:\\.[0-9]+)?)$";

  meta = {
    description = "Framebuffer device maintenance program";
    homepage = "http://users.telenet.be/geertu/Linux/fbdev/";
    license = lib.licenses.gpl2Only;
    mainProgram = "fbset";
    platforms = lib.platforms.linux;
  };
})
