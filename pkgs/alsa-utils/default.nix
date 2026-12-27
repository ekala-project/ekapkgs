{
  lib,
  stdenv,
  fetchurl,
  alsa-lib,
  bashNonInteractive,
  gettext,
  makeWrapper,
  pkg-config,
  ncurses,
  libsamplerate,
  pciutils,
  procps,
  tree,
  which,
  fftw,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "alsa-utils";
  version = "1.2.16";

  src = fetchurl {
    url = "mirror://alsa/utils/alsa-utils-${finalAttrs.version}.tar.bz2";
    hash = "sha256-CSOZ1eh0mh1eGI45MVdSHOxLdWk7YOu3m7znKM/yIyw=";
  };

  nativeBuildInputs = [
    gettext
    makeWrapper
    pkg-config
  ];

  buildInputs = [
    alsa-lib
    bashNonInteractive
    ncurses
    libsamplerate
    fftw.float
  ];

  configureFlags = [
    "--disable-xmlto"
    "--with-udev-rules-dir=$(out)/lib/udev/rules.d"
  ];

  installFlags = [ "ASOUND_STATE_DIR=$(TMPDIR)/dummy" ];

  postFixup = ''
    mv $out/bin/alsa-info.sh $out/bin/alsa-info
    wrapProgram $out/bin/alsa-info --prefix PATH : "${
      lib.makeBinPath [
        which
        pciutils
        procps
        tree
      ]
    }" --prefix PATH : $out/bin
  '';

  postInstall = ''
    rm -rf $out/lib/udev
  '';

  meta = {
    homepage = "http://www.alsa-project.org/";
    description = "ALSA, the Advanced Linux Sound Architecture utils";
    license = with lib.licenses; [
      gpl2Plus
      gpl2Only
      lgpl21Plus
    ];
    platforms = lib.platforms.linux;
  };
})
