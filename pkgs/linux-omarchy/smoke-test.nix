{
  runCommand,
  linux-omarchy,
  kmod,
}:

let
  kernel = linux-omarchy;
  release = kernel.modDirVersion;
  # NixOS appends boot.kernelPatches through this override.
  patched = kernel.override (args: {
    kernelPatches = args.kernelPatches ++ [
      {
        name = "host-patch";
        patch = null;
      }
    ];
  });
in
assert
  (map (p: p.name) patched.kernelPatches)
  == (map (p: p.name) kernel.kernelPatches ++ [ "host-patch" ]);
assert !(kernel.meta ? mainProgram);
runCommand "linux-omarchy-smoke-test" { nativeBuildInputs = [ kmod ]; } ''
  test -s ${kernel}/bzImage
  build=${kernel.dev}/lib/modules/${release}/build
  grep -Fx '${release}' "$build/include/config/kernel.release"
  grep -Fx 'CONFIG_SCHED_BORE=y' "$build/.config"
  grep -Fx 'CONFIG_MQ_IOSCHED_ADIOS=m' "$build/.config"
  # Resolve modules from the packaged tree without touching the running kernel.
  for driver in adios onboard_usb_dev thunderbolt; do
    test "$(modinfo -b ${kernel.modules} -k ${release} -F vermagic "$driver" | cut -d' ' -f1)" = '${release}'
  done
  touch "$out"
''
