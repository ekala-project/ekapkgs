{
  sdbus-cpp,
}:
sdbus-cpp.overrideAttrs (prevAttrs: {
  version = "2.2.1";
  src = prevAttrs.src.override {
    hash = "sha256-uC31StWk3qATPyshX7MkwrxEcBASeIv4e5/jtgzZzMQ=";
  };

  # Point meta.position at this file so ekapkgs-update edits the 2.x version here
  pos = __curPos;

  passthru = (prevAttrs.passthru or { }) // {
    # sdbus-cpp_2 is the 2.x API line; stay within it
    ekapkgs-update.semver-strategy = "minor";
  };
})
