{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  libxcrypt,
  gssapiSupport ? false,
  libkrb5,
  freeipmiSupport ? false,
  freeipmi,
  ipv6Support ? true,
  opensslSupport ? true,
  openssl,
  trustUdsCredSupport ? false,
  udsSupport ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "conserver";
  version = "8.4.0";

  src = fetchFromGitHub {
    owner = "bstansell";
    repo = "conserver";
    rev = "v${finalAttrs.version}";
    hash = "sha256-tp9of2ZcG5Q37ll+4P98lYcVauug0G8i08UtPHe9bho=";
  };

  nativeBuildInputs = [ autoreconfHook ];

  buildInputs = [
    libxcrypt
  ]
  ++ lib.optionals freeipmiSupport [ freeipmi ]
  ++ lib.optionals gssapiSupport [ libkrb5 ]
  ++ lib.optionals opensslSupport [ openssl ];

  configureFlags = [
    "--with-ccffile=/dev/null"
    "--with-cffile=/dev/null"
  ]
  ++ lib.optionals freeipmiSupport [ "--with-freeipmi=${freeipmi}/include" ]
  ++ lib.optionals gssapiSupport [ "--with-gssapi=${libkrb5.dev}/include" ]
  ++ lib.optionals ipv6Support [ "--with-ipv6" ]
  ++ lib.optionals opensslSupport [ "--with-openssl=${openssl.dev}/include" ]
  ++ lib.optionals trustUdsCredSupport [ "--with-trust-uds-cred" ]
  ++ lib.optionals udsSupport [ "--with-uds" ];

  # Disabled due to exist upstream cases failing 8/15 tests

  postPatch = ''
    # install -s calls the wrong strip program when cross compiling
    substituteInPlace \
      console/Makefile.in conserver/Makefile.in autologin/Makefile.in contrib/chat/Makefile.in \
      --replace-fail "@INSTALL_PROGRAM@ -s" "@INSTALL_PROGRAM@"
  '';

  meta = {
    homepage = "https://www.conserver.com/";
    description = "Application that allows multiple users to watch a serial console at the same time";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
  };
})
