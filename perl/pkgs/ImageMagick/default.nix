{
  buildPerlPackage,
  lib,
  imagemagick,
}:
buildPerlPackage rec {
  pname = "Image-Magick";
  inherit (imagemagick) version src;

  sourceRoot = "${src.name}/PerlMagick";

  buildInputs = [ imagemagick ];

  preConfigure = ''
    pushd ..
    chmod -R +rwX .
    ./configure --with-perl
    make perl-quantum-sources
    popd
  '';

  # version and src are inherited from imagemagick; updating imagemagick updates this
  passthru.ekapkgs-update.skip = true;

  meta = {
    description = "Object-oriented Perl interface to ImageMagick";
    license = lib.licenses.imagemagick;
  };
}
