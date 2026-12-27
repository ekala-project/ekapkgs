{
  stdenvNoCC,
  amd-microcode,
  libarchive,
}:

stdenvNoCC.mkDerivation {
  pname = "microcode-amd";
  inherit (amd-microcode) version;

  nativeBuildInputs = [ libarchive ];

  # Linux looks for this path in an uncompressed newc archive before the initrd.
  buildCommand = ''
    export LC_ALL=C
    path=kernel/x86/microcode/AuthenticAMD.bin
    mkdir -p "$out" kernel/x86/microcode
    cat ${amd-microcode}/lib/firmware/amd-ucode/*.bin > "$path"
    test -s "$path"
    touch -d "@$SOURCE_DATE_EPOCH" "$path"
    bsdtar --uid 0 --gid 0 --format ustar -cf - "$path" |
      bsdtar --format newc -cf "$out/amd-ucode.img" @-
  '';

  passthru.ekapkgs-update.skip = true;

  meta = {
    inherit (amd-microcode.meta) homepage license platforms;
    description = "Early boot microcode archive for AMD processors";
  };
}
