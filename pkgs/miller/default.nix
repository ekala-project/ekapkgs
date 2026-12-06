{
  lib,
  fetchFromGitHub,
  buildGoModule,
}:

buildGoModule (finalAttrs: {
  pname = "miller";
  version = "6.24.0";

  src = fetchFromGitHub {
    owner = "johnkerl";
    repo = "miller";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-FtqmGsL7L4JH0mebidqEQrxtc9C69o8bkCRhjN1Anzk=";
  };

  outputs = [
    "out"
    "man"
  ];

  vendorHash = "sha256-Y4IfqkFBSu/5L/3HKXpZEcuyk8Gb9GM/OqZEU4E2574=";

  postInstall = ''
    mkdir -p $man/share/man/man1
    mv ./man/mlr.1 $man/share/man/man1
  '';

  subPackages = [ "cmd/mlr" ];

  meta = {
    description = "Like awk, sed, cut, join, and sort for data formats such as CSV, TSV, JSON, JSON Lines, and positionally-indexed";
    homepage = "https://github.com/johnkerl/miller";
    license = lib.licenses.bsd2;
    mainProgram = "mlr";
    platforms = lib.platforms.all;
  };
})
