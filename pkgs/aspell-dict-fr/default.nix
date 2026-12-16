{
  lib,
  stdenv,
  fetchurl,
  aspell,
  which,
}:

stdenv.mkDerivation {
  pname = "aspell-dict-fr";
  version = "0.60.8";

  src = fetchurl {
    url = "mirror://gnu/aspell/dict/fr/aspell-fr-0.50-3.tar.bz2";
    sha256 = "sha256-+UIQR1GdKvmnpGbkM29ubqVSBrNWzTPIvRjLYmvyzpE=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    aspell
    which
  ];

  dontAddPrefix = true;

  configurePlatforms = [ ];

  preBuild = "makeFlagsArray=(dictdir=$out/lib/aspell datadir=$out/lib/aspell)";

  postInstall = ''
    rm -f $out/lib/aspell/u-deva.{cmap,cset}
  '';

  # The updater lists aspell's own releases for mirror://gnu/aspell/dict/*; accept only <ver>-<rev> dictionary versions
  passthru.ekapkgs-update.version-regex = "^([0-9.]+-[0-9]+)$";

  meta = {
    description = "Aspell dictionary for French";
    homepage = "http://ftp.gnu.org/gnu/aspell/dict/0index.html";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.all;
  };
}
