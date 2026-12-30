{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  xorg,
  imlib2,
  libjpeg,
  libpng,
  curl,
  libexif,
  perl,
  enableAutoreload ? !stdenv.hostPlatform.isDarwin,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "feh";
  version = "3.14";

  src = fetchFromGitHub {
    owner = "derf";
    repo = "feh";
    tag = finalAttrs.version;
    hash = "sha256-W1B33oNhbaryxqk6xtZxCtwV0yLFa6QFfc8XDDLr3Bc=";
  };

  outputs = [
    "out"
    "man"
    "doc"
  ];

  nativeBuildInputs = [ makeWrapper ];

  buildInputs = [
    xorg.libXt
    xorg.libX11
    xorg.libXinerama
    imlib2
    libjpeg
    libpng
    curl
    libexif
  ];

  makeFlags = [
    "PREFIX=${placeholder "out"}"
    "exif=1"
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin "verscmp=0"
  ++ lib.optional enableAutoreload "inotify=1";

  installTargets = [ "install" ];

  postInstall = ''
    wrapProgram "$out/bin/feh" --prefix PATH : "${
      lib.makeBinPath [
        libjpeg
      ]
    }" \
                               --add-flags '--theme=feh'
  '';

  nativeCheckInputs = lib.singleton (perl.withPackages (p: [ p.TestCommand ]));

  doCheck = true;

  meta = {
    description = "Light-weight image viewer";
    homepage = "https://feh.finalrewind.org/";
    license = lib.licenses.mit-feh;
    platforms = lib.platforms.unix;
    mainProgram = "feh";
  };
})
