{
  lib,
  stdenv,
  fetchurl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ddccontrol-db";
  version = "20261026";

  # Release archives ship the pre-generated CBOR database and compiled
  # translations, so ddccontrol-dbgen and gettext aren't needed.
  src = fetchurl {
    url = "https://github.com/ddccontrol/ddccontrol-db/releases/download/${finalAttrs.version}/ddccontrol-db-${finalAttrs.version}.tar.xz";
    hash = "sha256-4b609n1tzHSQ0akuPz5feIZlg2+CVzJcd7RLd45wO2k=";
  };

  meta = {
    description = "Monitor database for DDCcontrol";
    homepage = "https://github.com/ddccontrol/ddccontrol-db";
    license = lib.licenses.gpl2;
    platforms = lib.platforms.linux;
  };
})
