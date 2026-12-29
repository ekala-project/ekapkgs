{
  lib,
  stdenv,
  fetchurl,
  python3,
  pkg-config,
  readline,
  tdb,
  talloc,
  tevent,
  popt,
  libxslt,
  docbook-xsl-nons,
  docbook-xml-dtd,
  cmocka,
  waf,
  libxcrypt,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ldb";
  version = "2.9.2";

  src = fetchurl {
    url = "mirror://samba/ldb/ldb-${finalAttrs.version}.tar.gz";
    hash = "sha256-0VWIQALHnbscPYZC+LEBPy5SCzru/W6WQSrexbjWy8A=";
  };

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    pkg-config
    python3
    waf.hook
    libxslt
    docbook-xsl-nons
    docbook-xml-dtd.v4_2
    tdb
    tevent
  ];

  buildInputs = [
    python3
    readline
    tdb
    talloc
    tevent
    popt
    cmocka
    libxcrypt
  ];

  # glibc 2.44 provides C23 memset_explicit(dest, ch, len); the bundled
  # lib/replace wrongly called it with memset_s's 4-argument signature
  # (fixed upstream in samba's lib/replace).
  postPatch = ''
    substituteInPlace lib/replace/replace.c \
      --replace-fail "memset_explicit(dest, destsz, ch, count);" "memset_explicit(dest, ch, count);"
  '';

  # otherwise the configure script fails with
  # PYTHONHASHSEED=1 missing! Don't use waf directly, use ./configure and make!
  preConfigure = ''
    export PKGCONFIG="$PKG_CONFIG"
    export PYTHONHASHSEED=1
  '';

  wafPath = "buildtools/bin/waf";

  wafConfigureFlags = [
    "--bundled-libraries=NONE"
    "--builtin-libraries=replace"
    "--without-ldb-lmdb"
  ];

  # python-config from build Python gives incorrect values when cross-compiling.
  # If python-config is not found, the build falls back to using the sysconfig
  # module, which works correctly in all cases.
  PYTHON_CONFIG = "/invalid";

  stripDebugList = [
    "bin"
    "lib"
    "modules"
  ];

  meta = {
    description = "LDAP-like embedded database";
    homepage = "https://ldb.samba.org/";
    license = lib.licenses.lgpl3Plus;
    platforms = lib.platforms.all;
  };
})
