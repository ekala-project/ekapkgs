{
  stdenv,
  pkg-config,
  fcitx5,
  fcitx5-mozc,
  mozc,
}:

stdenv.mkDerivation {
  name = "fcitx5-mozc-input";

  dontUnpack = true;
  dontInstall = true;

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ fcitx5 ];

  buildPhase = ''
    runHook preBuild

    "$CXX" -std=c++20 ${./input.cc} -o input $(pkg-config --cflags --libs Fcitx5Core Fcitx5Module)
    export HOME="$TMPDIR/home" XDG_CONFIG_HOME="$TMPDIR/home/.config" XDG_RUNTIME_DIR="$TMPDIR/runtime"
    mkdir -p -m700 "$XDG_CONFIG_HOME" "$XDG_RUNTIME_DIR"
    export FCITX_ADDON_DIRS=${fcitx5-mozc}/lib/fcitx5:${fcitx5}/lib/fcitx5
    export FCITX_DATA_DIRS=${fcitx5-mozc}/share/fcitx5:${fcitx5}/share/fcitx5/testing:${fcitx5}/share/fcitx5

    # Keep the server tied to this test even outside a sandbox.
    ${mozc}/lib/mozc/mozc_server &
    server=$!
    trap 'kill "$server" 2>/dev/null || true' EXIT
    for _ in {1..100}; do
      test -s "$XDG_CONFIG_HOME/mozc/.session.ipc" && break
      kill -0 "$server"
      sleep 0.05
    done
    test -s "$XDG_CONFIG_HOME/mozc/.session.ipc"
    timeout 30s ./input --disable=all --enable=mozc,testfrontend,testui,testim
    touch "$out"

    runHook postBuild
  '';
}
