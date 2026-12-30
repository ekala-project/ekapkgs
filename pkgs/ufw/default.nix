{
  lib,
  python3Packages,
  fetchurl,
  gettext,
  grep,
  iptables,
  nftables,
  procps,
  iproute2,
}:

python3Packages.buildPythonApplication rec {
  pname = "ufw";
  version = "0.36.2";
  pyproject = false;
  dontBuild = true;

  src = fetchurl {
    url = "https://launchpad.net/ufw/${lib.versions.majorMinor version}/${version}/+download/ufw-${version}.tar.gz";
    hash = "sha256-Klepnuzva0TbNTftJSCzC643WfhGVFbiLkBM1kODi/U=";
  };

  postPatch = ''
    substituteInPlace setup.py \
      --replace-fail "from distutils.command.install import install as _install" $'import setuptools\nfrom distutils.command.install import install as _install' \
      --replace-fail "real_statedir = os.path.join('/lib', 'ufw')" "real_statedir = os.path.join(self.prefix, 'lib', 'ufw')" \
      --replace-fail "confdir = real_confdir" "confdir = os.path.join(self.prefix, 'etc')" \
      --replace-fail "script = os.path.join(prefix, 'sbin', 'ufw')" "script = os.path.join(prefix, 'bin', 'ufw')" \
      --replace-fail "'/usr/sbin', '/sbin'" "'${iptables}/bin'"

    substituteInPlace src/util.py \
      --replace-fail '"/sbin", "/bin"' '"${iptables}/bin"'

    substituteInPlace src/ufw-init-functions \
      --replace-fail 'PATH="/sbin:/bin:/usr/sbin:/usr/bin"' \
        'PATH="${
          lib.makeBinPath [
            iptables
            iproute2
            procps
            grep
          ]
        }:$PATH:/sbin:/bin:/usr/sbin:/usr/bin"'
  '';

  nativeBuildInputs = [
    gettext
    python3Packages.setuptools
  ];

  propagatedBuildInputs = [
    iptables
    nftables
    procps
    iproute2
  ];

  installPhase = ''
    python3 setup.py install --prefix="$out"
  '';

  meta = {
    description = "Uncomplicated Firewall — easy-to-use frontend for iptables";
    homepage = "https://launchpad.net/ufw";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    mainProgram = "ufw";
  };
}
