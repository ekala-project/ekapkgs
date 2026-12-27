{
  lib,
  stdenvNoCC,
  fetchFromGitLab,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "xe-firmware";
  version = "20261124";

  src = fetchFromGitLab {
    owner = "kernel-firmware";
    repo = "linux-firmware";
    tag = finalAttrs.version;
    hash = "sha256-Ct4jJPNdd809bev7Mwpe/Kk3gJEVa2QBI4d5EfIKCzg=";
    sparseCheckout = [
      "xe"
      "LICENSES"
    ];
  };

  buildCommand = ''
    cd "$src"
    bash -e copy-firmware.sh --path xe/ "$out/lib/firmware"
    install -Dm644 LICENSES/LICENSE.xe "$out/share/doc/xe-firmware/LICENSE"

    # Panther Lake requires all three firmware images.
    for image in ptl_guc_70.bin ptl_huc.bin ptl_gsc_1.bin; do
      test -s "$out/lib/firmware/xe/$image"
    done
  '';

  meta = {
    description = "Intel Xe GPU firmware from linux-firmware";
    homepage = "https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git";
    license = lib.licenses.unfreeRedistributableFirmware;
    platforms = lib.platforms.linux;
    sourceProvenance = [ lib.sourceTypes.binaryFirmware ];
  };
})
