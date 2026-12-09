{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  gettext,
  guile,
  pkg-config,
  texinfo,
  curl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "guile-curl";
  version = "1.0.1";

  src = fetchFromGitHub {
    owner = "spk121";
    repo = "guile-curl";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sZonIClwyBFyL8XYsUeC6elsh86FAot6CjgE/aQWKxg=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    guile
    pkg-config
    texinfo
  ];

  buildInputs = [
    guile
    curl
  ];

  # Install into $out rather than the directories reported by guile
  configureFlags = [ "--with-gnu-filesystem-hierarchy" ];

  # guile.m4 needs AC_LIB_LINKFLAGS_FROM_LIBS from gettext's lib-link.m4
  preAutoreconf = ''
    addToSearchPath ACLOCAL_PATH ${gettext}/share/gettext/m4
  '';

  meta = {
    description = "Bindings to cURL for GNU Guile";
    homepage = "https://github.com/spk121/guile-curl";
    changelog = "https://github.com/spk121/guile-curl/releases/tag/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.gpl3Plus;
    platforms = guile.meta.platforms;
  };
})
