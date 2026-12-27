{
  symlinkJoin,
  callPackage,
  mozc,
}:

# Use the same protocol and server path as the matching Mozc build.
symlinkJoin {
  pname = "fcitx5-mozc";
  inherit (mozc) version;
  paths = [ mozc.addon ];

  passthru.ekapkgs-update.skip = true;
  passthru.tests.input = callPackage ./test-input.nix { };

  meta = {
    description = "Mozc Japanese input method for Fcitx 5";
    homepage = "https://github.com/fcitx/mozc";
    inherit (mozc.meta) license platforms;
  };
}
