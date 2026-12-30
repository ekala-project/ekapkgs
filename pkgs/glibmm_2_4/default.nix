{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  m4,
  glib,
  libsigcxx_2_0,
  gnome,
  meson,
  ninja,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "glibmm";
  version = "2.66.10";

  strictDeps = true;

  src = fetchurl {
    url = "mirror://gnome/sources/glibmm/${lib.versions.majorMinor finalAttrs.version}/glibmm-${finalAttrs.version}.tar.xz";
    hash = "sha256-K2F4AgOu2Y5wHT6lfI81PnyK2pcGp5vngvbFFT3QNcA=";
  };

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    pkg-config
    ninja
    m4
    glib # for glib-compile-schemas
  ];

  propagatedBuildInputs = [
    glib
    libsigcxx_2_0
  ];

  doCheck = false; # fails. one test needs the net, another /etc/fstab

  meta = {
    description = "C++ interface to the GLib library";

    homepage = "https://gtkmm.org/";

    license = lib.licenses.lgpl2Plus;

    platforms = lib.platforms.unix;
  };
})
