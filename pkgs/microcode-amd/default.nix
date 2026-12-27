{
  lib,
  stdenvNoCC,
  fetchFromGitLab,
  libarchive,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "microcode-amd";
  version = "20261124";

  src = fetchFromGitLab {
    owner = "kernel-firmware";
    repo = "linux-firmware";
    tag = finalAttrs.version;
    hash = "sha256-Y4X34OoihcBJxop7i3dlF8MHj4hjQ8zHms/r453FWV4=";
    sparseCheckout = [
      "amd-ucode"
      "LICENSES"
    ];
  };

  nativeBuildInputs = [ libarchive ];

  # Linux looks for this path in an uncompressed newc archive before the initrd.
  buildCommand = ''
    export LC_ALL=C
    path=kernel/x86/microcode/AuthenticAMD.bin
    mkdir -p kernel/x86/microcode
    install -Dm644 "$src/LICENSES/LICENSE.amd-ucode" "$out/share/doc/microcode-amd/LICENSE"
    cat "$src"/amd-ucode/*.bin > "$path"
    test -s "$path"
    touch -d "@$SOURCE_DATE_EPOCH" "$path"
    bsdtar --uid 0 --gid 0 --format ustar -cf - "$path" |
      bsdtar --format newc -cf "$out/amd-ucode.img" @-
  '';

  meta = {
    description = "Early boot microcode archive for AMD processors";
    homepage = "https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git";
    license = lib.licenses.unfreeRedistributableFirmware;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryFirmware ];
  };
})
