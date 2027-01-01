{
  lib,
  python3Packages,
  fetchFromGitHub,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  version = "5.2";
  pname = "buku";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jarun";
    repo = "buku";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-jCyiNQdsVUxw1eviqbPORv7HgchArovm+49OSU4ktfc=";
  };

  nativeBuildInputs = with python3Packages; [
    setuptools
  ];

  propagatedBuildInputs = with python3Packages; [
    cryptography
    beautifulsoup4
    certifi
    urllib3
    html5lib
  ];

  postInstall = ''
    make install PREFIX=$out

    mkdir -p $out/share/zsh/site-functions $out/share/bash-completion/completions $out/share/fish/vendor_completions.d
    cp auto-completion/zsh/* $out/share/zsh/site-functions
    cp auto-completion/bash/* $out/share/bash-completion/completions
    cp auto-completion/fish/* $out/share/fish/vendor_completions.d

    rm -f $out/bin/bukuserver
  '';

  meta = {
    description = "Private cmdline bookmark manager";
    mainProgram = "buku";
    homepage = "https://github.com/jarun/Buku";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.unix;
  };
})
