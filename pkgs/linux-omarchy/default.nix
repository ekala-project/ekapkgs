# Port of omacom/omarchy-pkgs pkgbuilds/linux-omarchy, 1:7.3.10-4.
# Keep the kernel and patch collection pinned together. The source build
# never runs the packaging scripts or installs another distro's module key.
{
  lib,
  fetchFromGitHub,
  fetchurl,
  applyPatches,
  callPackage,
  linux-support,
  llvmPackages,
}:

let
  version = "7.3.10";
  release = "4";
  suffix = "-${release}-omarchy";

  upstream = fetchFromGitHub {
    owner = "omacom";
    repo = "omarchy-pkgs";
    rev = "d3cc0c127a93445389ea002b943cffdd90f3c2f4";
    hash = "sha256-1C0L42GqlBeIwSCe5rE5tSice7FR4EII+l1VzIfQXJI=";
  };

  # Apply the same series once for Kconfig and the kernel build. Fail on
  # order changes, skipped patches or context drift when updating either pin.
  source = applyPatches {
    name = "linux-omarchy-${version}-${release}-source";
    src = fetchurl {
      url = "mirror://kernel/linux/kernel/v7.x/linux-${version}.tar.xz";
      hash = "sha256-QtDpenVz83e5jzcraaccTnVRyWlJN5FxNPB21JYQMKE=";
    };
    postPatch = ''
      dir=${upstream}/pkgbuilds/linux-omarchy
      grep -Fx 'pkgver=${version}' "$dir/PKGBUILD"
      grep -Fx 'pkgrel=${release}' "$dir/PKGBUILD"
      export LC_ALL=C
      patches=("$dir"/*.patch)
      test "''${#patches[@]}" -eq 225
      sed -nE 's/^  ([[:alnum:]._-]+\.patch)\{,\.sig\}$/\1/p' "$dir/PKGBUILD" > "$TMPDIR/series"
      printf '%s\n' "''${patches[@]##*/}" | diff -u "$TMPDIR/series" -
      for file in "''${patches[@]}"; do
        echo "Applying ''${file##*/}"
        patch --batch -Np1 --fuzz=0 < "$file"
      done
      echo "${suffix}" > localversion.10-omarchy
    '';
  };

  # Override the common defaults while leaving lib.mkForce available to hosts.
  tune = lib.mkOverride 90;

  kernel =
    (linux-support.buildLinux {
      pname = "linux-omarchy";
      inherit version;
      modDirVersion = version + suffix;
      src = source;

      kernelPatches = with linux-support.kernelPatches; [
        bridge_stp_helper
        request_key_helper
        # Upstream patch 0593 supplies THIS_MODULE through a macro, but misses
        # the onboard hub driver enabled by the common configuration.
        {
          name = "onboard-usb-registration";
          patch = ./onboard-usb-registration.patch;
        }
        # Patch 0760 adds an optional parent to the thermal core. Keep the
        # device-tree registration path parentless like the legacy wrapper.
        {
          name = "thermal-of-parent";
          patch = ./thermal-of-parent.patch;
        }
      ];

      # Match the desktop settings on top of the common hardware coverage,
      # module signing, reproducible builds and initrd requirements.
      structuredExtraConfig = with lib.kernel; {
        SCHED_BORE = yes;
        PREEMPT = tune yes;
        PREEMPT_LAZY = tune no;
        PREEMPT_DYNAMIC = yes;
        RCU_EXPERT = yes;
        RCU_BOOST = yes;
        RCU_CPU_STALL_TIMEOUT = freeform "60";
        HZ_1000 = yes;
        # CC_OPTIMIZE_FOR_PERFORMANCE_O3 is left off: clang -O3 trips FORTIFY
        # false positives (e.g. drm/gud), and the kernels here build with clang.
        MQ_IOSCHED_ADIOS = module;
        IOSCHED_BFQ = tune yes;
        NET_SCH_FQ = module;
        NET_SCH_FQ_CODEL = yes;
        # TCP_CONG_BBR stays built in: the common configuration makes it the default.
        BTRFS_FS = yes;
        # Leave EFI lockdown and IMA policy to the host.
        IMA_DEFAULT_HASH_SHA256 = option yes;
        # Match upstream x86_64. Patch 0500 changes the i.MX audio DMA
        # interface but leaves its ARM-only ASRC driver on the old API.
        SND_SOC_FSL_ASRC = no;
      };

      extraMeta = {
        branch = lib.versions.majorMinor version;
        platforms = [ "x86_64-linux" ];
        description = "Omarchy Linux kernel with BORE and ADIOS";
      };
    }).override
      {
        # Same toolchain as the mainline kernels (works around a GCC 15 ICE).
        stdenv = llvmPackages.stdenv;
        extraMakeFlags = [ "LD=${lib.getExe' llvmPackages.lld "ld.lld"}" ];
      };
in
kernel.overrideAttrs (old: {
  passthru = old.passthru // {
    pkgs = linux-support.packagesFor kernel;
    # The tarball and the omarchy-pkgs patch series must be bumped together.
    ekapkgs-update.skip = true;
    tests = (old.passthru.tests or { }) // {
      smoke = callPackage ./smoke-test.nix { linux-omarchy = kernel; };
    };
  };
})
