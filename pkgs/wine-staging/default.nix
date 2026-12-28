{
  lib,
  wine,
  fetchurl,
  fetchFromGitLab,
  autoconf,
  gitMinimal,
  llvmPackages,
  perl,
  python3,
  runCommand,
}:

wine.overrideAttrs (
  finalAttrs: old:
  let
    staging = fetchFromGitLab {
      domain = "gitlab.winehq.org";
      owner = "wine";
      repo = "wine-staging";
      tag = "v${finalAttrs.version}";
      hash = "sha256-JphzwUoaKzrVhH8Kb5hmATuEoQw0uHnGUKDJg4mK3DM=";
    };
  in
  {
    pname = "wine-staging";
    version = "11.23";

    src = fetchurl {
      url = "https://dl.winehq.org/wine/source/${lib.versions.major finalAttrs.version}.x/wine-${finalAttrs.version}.tar.xz";
      hash = "sha256-s+7uiDc4Oz7vtl5blYUaJWjR3FRwLLEAIH3QCCsaIn8=";
    };

    # Use the unwrapped compiler for PE targets. Wine supplies compiler-rt
    # and the Windows headers, so neither MinGW nor 32-bit Linux is needed.
    nativeBuildInputs = old.nativeBuildInputs ++ [
      autoconf
      gitMinimal
      perl
      python3
      llvmPackages.clang-unwrapped
      llvmPackages.llvm
      llvmPackages.lld
    ];

    configureFlags = [
      "--enable-archs=x86_64,i386"
      "--with-mingw=clang"
    ]
    ++ lib.remove "--enable-win64" old.configureFlags;

    # Wine 11.23 already incorporates the stable branch's PE backport.
    patches = [ ../wine/cert-path.patch ];

    prePatch = ''
      cp -r ${staging}/{patches,staging} .
      chmod -R u+w patches staging
      patchShebangs --build patches/gitapply.sh
      python3 staging/patchinstall.py --all --no-autoconf
    '';

    postPatch = ''
      patchShebangs --build tools
      autoreconf -f
      ./tools/make_requests
    '';

    passthru = (old.passthru or { }) // {
      ekapkgs-update = {
        github-repo = "wine-staging/wine-staging";
        version-regex = "^v([0-9]+\\.[0-9]+)$";
      };

      tests.wow64 = runCommand "wine-staging-test" { } ''
        ${finalAttrs.finalPackage}/bin/wine --version | grep -Fx 'wine-${finalAttrs.version} (Staging)'
        for arch in i386 x86_64; do
          test -s "${finalAttrs.finalPackage}/lib/wine/$arch-windows/ntdll.dll"
        done
        touch "$out"
      '';
    };

    meta = old.meta // {
      description = "Wine with the Staging patch set and WoW64 support";
      homepage = "https://gitlab.winehq.org/wine/wine-staging";
    };
  }
)
