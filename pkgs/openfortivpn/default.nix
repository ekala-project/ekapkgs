{
  stdenv,
  lib,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  openssl,
  systemd,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "openfortivpn";
  version = "1.24.2";

  src = fetchFromGitHub {
    owner = "adrienverge";
    repo = "openfortivpn";
    tag = "v${finalAttrs.version}";
    hash = "sha256-KeyZuIK2MSc6zO26u7BsZI/aViZtBkiZ9IXIGkhIOtw=";
  };

  # we cannot write the config file to /etc and as we don't need the file, so drop it
  postPatch = ''
    substituteInPlace Makefile.am \
      --replace '$(DESTDIR)$(confdir)' /tmp
  '';

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    openssl
    systemd
  ];

  configureFlags = [
    "--sysconfdir=/etc"
    "--with-systemdsystemunitdir=${placeholder "out"}/lib/systemd/system"
  ];

  meta = {
    description = "Client for PPP+SSL VPN tunnel services";
    homepage = "https://github.com/adrienverge/openfortivpn";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "openfortivpn";
  };
})
