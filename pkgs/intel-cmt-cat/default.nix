{
  lib,
  stdenv,
  fetchFromGitHub,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "26.11";
  pname = "intel-cmt-cat";

  src = fetchFromGitHub {
    owner = "intel";
    repo = "intel-cmt-cat";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-Dob5mngETWKPqTSw/LRrpV9/f7nEF6FBdCpjMvK5n+w=";
  };

  makeFlags = [
    "PREFIX=$(out)"
    "NOLDCONFIG=y"
  ];

  meta = {
    description = "User space software for Intel(R) Resource Director Technology";
    homepage = "https://github.com/intel/intel-cmt-cat";
    license = lib.licenses.bsd3;
    platforms = [ "x86_64-linux" ];
  };
})
