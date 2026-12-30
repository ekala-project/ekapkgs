{
  lib,
  stdenv,
  fetchgit,
  perl,
  makeWrapper,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "myrepos";
  version = "1.20180726";

  src = fetchgit {
    url = "git://myrepos.branchable.com/";
    tag = finalAttrs.version;
    hash = "sha256-RVdYX2Hw3MvlvtLkxeV+fTfY0zAaGiXpfAxVeoPh8Eo=";
  };

  nativeBuildInputs = [ makeWrapper ];

  buildInputs = [ perl ];

  makeFlags = [
    "PREFIX=$(out)"
  ];

  postInstall = ''
    wrapProgram $out/bin/mr \
      --prefix PERL5LIB : "${perl}/lib/perl5"
  '';

  meta = {
    description = "Tool to manage all your version control repos";
    homepage = "https://myrepos.branchable.com/";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.all;
    mainProgram = "mr";
  };
})
