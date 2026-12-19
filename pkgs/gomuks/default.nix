{
  lib,
  buildGoModule,
  fetchFromGitHub,
  makeWrapper,
  olm,
}:

buildGoModule rec {
  pname = "gomuks";
  version = "0.3.1";

  src = fetchFromGitHub {
    owner = "gomuks";
    repo = "gomuks";
    tag = "v${version}";
    sha256 = "sha256-bDJXo8d9K5UO599HDaABpfwc9/dJJy+9d24KMVZHyvI=";
  };

  vendorHash = "sha256-0my58bVKLWbdTwhAnXMruNjujd07NXFn4bkRe1cUYpE=";

  nativeBuildInputs = [ makeWrapper ];

  buildInputs = [ olm ];

  # The terminal client is discontinued; v0.YYMM.x tags are the unrelated web/desktop rewrite
  passthru.ekapkgs-update.version-regex = "^v(0\\.[0-3]\\.[0-9]+)$";

  meta = {
    homepage = "https://maunium.net/go/gomuks/";
    description = "Terminal based Matrix client written in Go";
    mainProgram = "gomuks";
    license = lib.licenses.agpl3Plus;
    platforms = lib.platforms.unix;
  };
}
