{
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  lib,
  stdenv,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "libetebase";
  version = "0.7.0";

  src = fetchFromGitHub {
    owner = "etesync";
    repo = "libetebase";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6tucrZYciewyo0rBn+Hv1BQYMYRmAOnTvZVoY5u8SwA=";
  };

  cargoHash = "sha256-4ewzLyy92Et82U99USUkeS3Iej45YqmjHUl01X4Uz5s=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ openssl ];

  postInstall = ''
    install -d $out/lib/pkgconfig
    sed s#@prefix@#$out#g etebase.pc.in > $out/lib/pkgconfig/etebase.pc
    install -Dm644 EtebaseConfig.cmake -t $out/lib/cmake/Etebase
    install -Dm644 target/etebase.h -t $out/include/etebase
    ln -s $out/lib/libetebase.so $out/lib/libetebase.so.0
  '';

  meta = {
    description = "C library for Etebase";
    homepage = "https://www.etebase.com/";
    license = lib.licenses.bsd3;
    broken = stdenv.hostPlatform.isDarwin;
    pkgConfigModules = [ "etebase" ];
  };
})
