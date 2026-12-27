{
  lib,
  stdenvNoCC,
  fetchFromGitLab,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "cirrus-firmware";
  version = "20261124";

  src = fetchFromGitLab {
    owner = "kernel-firmware";
    repo = "linux-firmware";
    tag = finalAttrs.version;
    hash = "sha256-np6IHoqCVAKe+AaEAuk77SM+w76mB6gEkAChdExYZ6A=";
    sparseCheckout = [
      "cirrus"
      "LICENSES"
    ];
  };

  buildCommand = ''
    # WHENCE maps board-specific aliases to the shared DSP firmware.
    cd "$src"
    bash -e copy-firmware.sh --path cirrus/ "$out/lib/firmware"
    install -Dm644 LICENSES/LICENSE.cirrus "$out/share/doc/cirrus-firmware/LICENSE"

    # Check both speaker variants and all four amplifier tunings on Dell XPS.
    for prefix in "$out"/lib/firmware/cirrus/cs35l57-b2-dsp1-misc-10280db{9,a}-spkid{0,1}; do
      test -s "$prefix.wmfw"
      for channel in l2u2 l2u3 l3u0 l3u1; do
        test -s "$prefix-$channel.bin"
      done
    done
  '';

  meta = {
    description = "Cirrus Logic audio firmware and amplifier tunings from linux-firmware";
    homepage = "https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git";
    license = lib.licenses.unfreeRedistributableFirmware;
    platforms = lib.platforms.linux;
    sourceProvenance = [ lib.sourceTypes.binaryFirmware ];
  };
})
