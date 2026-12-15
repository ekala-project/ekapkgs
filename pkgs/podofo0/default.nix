{
  podofo,
  libidn,
}:
podofo.overrideAttrs (prevAttrs: {
  version = "0.10.6";
  src = prevAttrs.src.override {
    hash = "sha256-DlCKQYlsgTfnZACk6yTeoIiaOL5AtICcHjRd8jl0RkI=";
  };
  buildInputs = prevAttrs.buildInputs ++ [ libidn ];

  # Point meta.position at this file so ekapkgs-update edits the 0.10.x version here
  pos = __curPos;

  passthru = (prevAttrs.passthru or { }) // {
    # podofo0 is the 0.10.x API line; 1.x is the incompatible podofo package
    ekapkgs-update.semver-strategy = "patch";
  };
})
