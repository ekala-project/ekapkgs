{
  lib,
  stdenv,
  fetchgit,
  fetchpatch,
  autoreconfHook,
  gettext,
  gnutls,
  jansson,
  libselinux,
  libxml2,
  mailcap,
  makeWrapper,
  ncurses,
  pkg-config,
  sqlite,
  texinfo,
  zlib,
  acl,
  gpm,
  dbus,
  systemdLibs,
  harfbuzz,
  giflib,
  glib-networking,
  gsettings-desktop-schemas,
  gtk3,
  libjpeg,
  libpng,
  librsvg,
  libtiff,
  libwebp,
  libxpm,
  wrapGAppsHook3,
  runCommand,
  withPgtk ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = if withPgtk then "emacs-pgtk" else "emacs-nox";
  version = "31.1";

  src = fetchgit {
    url = "https://https.git.savannah.gnu.org/git/emacs.git";
    tag = "emacs-${finalAttrs.version}";
    hash = "sha256-lFT5Vt49G17t/fRm5yppO5p9ui10I9JNJVaGO1GPZFI=";
  };

  patches = [
    (fetchpatch {
      name = "CVE-2026-108976.patch";
      url = "https://cgit.git.savannah.gnu.org/cgit/emacs.git/patch/?id=044b0203267db3b7912325d076d79a79000afe75";
      hash = "sha256-kHS75QQhYun5tgZQ7FEQHp95URW0E4iY6MDk1wQBxVk=";
      includes = [
        "lisp/net/tramp-archive.el"
        "lisp/net/tramp.el"
      ];
    })
    (fetchpatch {
      name = "CVE-2024-53920.patch";
      url = "https://cgit.git.savannah.gnu.org/cgit/emacs.git/patch/?id=abc802ee2eb0b1663349ddf22a461f8e54a383fb";
      hash = "sha256-ViRD4E27WDs7lLO6YPNroMo3Zq5/ASqMlmNtVI1V/Lo=";
    })
    (fetchpatch {
      name = "fix-arbitrary-code-execution-in-dot-dir-locals-dot-el-handling.patch";
      url = "https://cgit.git.savannah.gnu.org/cgit/emacs.git/patch/?id=205ae0b0583dbfe09e258164adbc49e130645221";
      hash = "sha256-rayjdQz0gCLAXP6Rkm+bzWrTM7lVvIPc66iPMPMyauc=";
    })
    (fetchpatch {
      name = "fix-regression-after--fix-arbitrary-code-execution-in-dot-dir-locals-dot-el-handling.patch";
      url = "https://cgit.git.savannah.gnu.org/cgit/emacs.git/patch/?id=5bf385dad6e5a2c2a9584252b99484cdbfeae66b";
      hash = "sha256-ucrwZ+r6mKdw/fmJIyFxOjFSnA0CI8nVsDQutJloGSU=";
    })
  ];

  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    gettext
    makeWrapper
    pkg-config
    texinfo
  ]
  ++ lib.optional withPgtk wrapGAppsHook3;

  buildInputs = [
    acl
    dbus
    gnutls
    gpm
    (lib.getDev harfbuzz)
    jansson
    libselinux
    libxml2
    ncurses
    sqlite
    systemdLibs
    zlib
  ]
  ++ lib.optionals withPgtk [
    giflib
    glib-networking
    gsettings-desktop-schemas
    gtk3
    libjpeg
    libpng
    librsvg
    libtiff
    libwebp
    libxpm
  ];

  hardeningDisable = [ "format" ];

  postPatch = ''
    rm -fr .git

    substituteInPlace src/Makefile.in \
      --replace-warn 'RUN_TEMACS = ./temacs' 'RUN_TEMACS = env -i ./temacs'

    substituteInPlace lisp/international/mule-cmds.el \
      --replace-warn /usr/share/locale ${gettext}/share/locale

    for makefile_in in $(find . -name Makefile.in -print); do
      substituteInPlace $makefile_in --replace-warn /bin/pwd pwd
    done

    substituteInPlace lisp/net/mailcap.el \
      --replace-fail '"/etc/mime.types"' \
                     '"/etc/mime.types" "${mailcap}/etc/mime.types"' \
      --replace-fail '("/etc/mailcap" system)' \
                     '("/etc/mailcap" system) ("${mailcap}/etc/mailcap" system)'
  '';

  configureFlags = [
    "--disable-build-details"
    "--with-modules"
    (lib.withFeature withPgtk "pgtk")
  ]
  ++ lib.optionals (!withPgtk) [
    "--with-x-toolkit=no"
    "--without-xft"
    "--without-x"
    "--without-xpm"
    "--without-jpeg"
    "--without-tiff"
    "--without-gif"
    "--without-png"
    "--without-rsvg"
    "--without-toolkit-scroll-bars"
    "--without-gsettings"
    "--without-cairo"
    "--without-webp"
  ]
  ++ [
    "--without-imagemagick"
    "--without-xwidgets"
    "--without-gconf"
    "--without-native-compilation"
    "--without-mailutils"
    "--without-tree-sitter"
    "--without-xinput2"
    "--without-small-ja-dic"
    "--with-compress-install"
    "--with-dbus"
    "--with-selinux"
    "--with-json"
  ];

  installTargets = [
    "tags"
    "install"
  ];

  postInstall = ''
    mkdir -p $out/share/emacs/site-lisp

    $out/bin/emacs --batch -f batch-byte-compile $out/share/emacs/site-lisp/site-start.el || true

    siteVersionDir=$(ls $out/share/emacs | grep -v site-lisp | head -n 1)

    rm -rf $out/share/emacs/$siteVersionDir/site-lisp

    for srcdir in src lisp lwlib ; do
      dstdir=$out/share/emacs/$siteVersionDir/$srcdir
      mkdir -p $dstdir
      find $srcdir -name "*.[chm]" -exec cp {} $dstdir \;
      cp $srcdir/TAGS $dstdir || true
      echo '((nil . ((tags-file-name . "TAGS"))))' > $dstdir/.dir-locals.el
    done
  '';

  passthru.tests = lib.optionalAttrs (withPgtk && !stdenv.isCross) {
    desktop = runCommand "emacs-pgtk-desktop" { emacs = finalAttrs.finalPackage; } ''
      test -s "$emacs/share/applications/emacs.desktop"
      "$emacs/bin/emacs" --quick --batch --eval '(princ system-configuration-features)' | grep -w PGTK
      touch "$out"
    '';
  };

  meta = {
    homepage = "https://www.gnu.org/software/emacs/";
    description =
      if withPgtk then
        "Extensible GNU text editor with native GTK 3 and Wayland support"
      else
        "Extensible, customizable GNU text editor (terminal-only)";
    license = lib.licenses.gpl3Plus;
    platforms = if withPgtk then lib.platforms.linux else lib.platforms.unix;
    mainProgram = "emacs";
  };
})
