{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "dnglab";
  version = "0.9.0";

  src = fetchFromGitHub {
    owner = "dnglab";
    repo = "dnglab";
    tag = "v${finalAttrs.version}";
    # darwin/linux hash mismatch
    postFetch = ''
      rm -rf "$out"/rawler/data/testdata/cameras/Canon/{"EOS REBEL T7i","EOS Rebel T7i"}
    '';
    hash = "sha256-PcVf+rZxyJqY+pNh+BnH/hyLH8fwXACfQnAcaunpJ4c=";
  };

  cargoHash = "sha256-aHf7yOdRTiLcFtyRSvJNrtXbI3S3J6gL0TsAa+nREO0=";

  postInstall = ''
    rm $out/bin/benchmark $out/bin/identify
  '';

  meta = {
    description = "Camera RAW to DNG file format converter";
    homepage = "https://github.com/dnglab/dnglab";
    license = lib.licenses.lgpl21Only;
    mainProgram = "dnglab";
  };
})
