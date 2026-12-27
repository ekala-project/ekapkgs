{
  lib,
  libretro,
  libretro-core-info,
  makeBinaryWrapper,
  retroarch-assets,
  retroarch-bare,
  retroarch-joypad-autoconfig,
  symlinkJoin,
  writeText,
}:

let
  wrap =
    {
      cores ? [ ],
      settings ? { },
    }:
    let
      coreDirs = lib.unique (map (core: core.libretroCore) cores);
      config = {
        assets_directory = "${retroarch-assets}/share/retroarch/assets";
        joypad_autoconfig_dir = "${retroarch-joypad-autoconfig}/share/libretro/autoconfig";
        libretro_info_path = "${libretro-core-info}/share/retroarch/cores";
      }
      // lib.optionalAttrs (cores != [ ]) {
        libretro_directory = "@retroarch@${lib.head coreDirs}";
      }
      // settings;
      configFile = writeText "retroarch.cfg" (
        lib.generators.toKeyValue {
          mkKeyValue = lib.generators.mkKeyValueDefault {
            mkValueString = v: ''"${v}"'';
          } " = ";
        } config
      );
    in
    assert lib.assertMsg (builtins.length coreDirs <= 1) "RetroArch requires one shared core directory";
    symlinkJoin {
      pname = "retroarch-with-cores";
      inherit (retroarch-bare) version;
      paths = [ retroarch-bare ] ++ cores;
      nativeBuildInputs = [ makeBinaryWrapper ];

      postBuild = ''
        # Installed cores provide standalone launchers, but the combined
        # frontend needs only the libraries.
        find "$out/bin" -name 'retroarch-*' -type l -delete
        mkdir -p "$out/share/retroarch"
        substitute ${configFile} "$out/share/retroarch/retroarch.cfg" \
          --subst-var-by retroarch "$out"
        # An appended config survives unloading content and game overrides.
        wrapProgram "$out/bin/retroarch" \
          --add-flags "--appendconfig=$out/share/retroarch/retroarch.cfg"
      '';

      passthru = {
        inherit cores;
        unwrapped = retroarch-bare;
        withCores =
          select:
          wrap {
            cores = select libretro;
            inherit settings;
          };
      };

      meta = {
        inherit (retroarch-bare.meta)
          changelog
          description
          homepage
          mainProgram
          platforms
          broken
          ;
        license = lib.unique (lib.flatten (map (pkg: pkg.meta.license) ([ retroarch-bare ] ++ cores)));
      };
    };
in
wrap
