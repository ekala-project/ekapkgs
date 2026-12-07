{
  fetchFromGitHub,
  lib,
  stdenv,
  gtk3,
  pkg-config,
  libgsf,
  libofx,
  autoreconfHook,
  intltool,
  adwaita-icon-theme,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "grisbi";
  version = "3.92.1";

  src = fetchFromGitHub {
    owner = "grisbi";
    repo = "grisbi";
    tag = "upstream_version_${lib.replaceStrings [ "." ] [ "_" ] finalAttrs.version}";
    hash = "sha256-hbj9icDH49PQWYHKBT8H6zoOhBdPeR8kb9ybFGa8Vp4=";
  };

  nativeBuildInputs = [
    pkg-config
    gtk3.wrapGAppsHook
    intltool
    autoreconfHook
  ];

  buildInputs = [
    gtk3
    libgsf
    libofx
    adwaita-icon-theme
  ];

  meta = {
    description = "Personnal accounting application";
    mainProgram = "grisbi";
    longDescription = ''
      Grisbi is an application written by French developers, so it perfectly
      respects French accounting rules. Grisbi can manage multiple accounts,
      currencies and users. It manages third party, expenditure and receipt
      categories, budgetary lines, financial years, budget estimates, bankcard
      management and other information that make Grisbi adapted for
      associations.
    '';
    homepage = "https://grisbi.org";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
  };
})
