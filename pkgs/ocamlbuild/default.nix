{
  lib,
  stdenv,
  fetchFromGitHub,
  ocaml,
  which,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ocamlbuild";
  version = "0.16.1";

  src = fetchFromGitHub {
    owner = "ocaml";
    repo = "ocamlbuild";
    tag = finalAttrs.version;
    hash = "sha256-RpHVX0o4QduN73j+omlZlycRJaGZWfwHO5kq/WsEGZE=";
  };

  nativeBuildInputs = [
    ocaml
    which
  ];

  buildInputs = [ ocaml ];

  # Install dirs are baked into Makefile.config by `make configure`; otherwise
  # they default to the (read-only) ocaml prefix / empty paths
  configurePhase = ''
    runHook preConfigure
    make configure \
      "OCAMLBUILD_PREFIX=$out" \
      "OCAMLBUILD_BINDIR=$out/bin" \
      "OCAMLBUILD_LIBDIR=$out/lib/ocaml" \
      "OCAMLBUILD_MANDIR=$out/share/man"
    runHook postConfigure
  '';

  installFlags = [ "CHECK_IF_PREINSTALLED=false" ];

  meta = {
    description = "Generic build tool for building OCaml library and programs";
    homepage = "https://github.com/ocaml/ocamlbuild";
    license = lib.licenses.lgpl2Plus;
    platforms = lib.platforms.unix;
    mainProgram = "ocamlbuild";
  };
})
