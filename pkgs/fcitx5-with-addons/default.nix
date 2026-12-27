{
  lib,
  symlinkJoin,
  makeBinaryWrapper,
  fcitx5,
  fcitx5-qt,
  fcitx5-gtk,
  fcitx5-configtool,
  gdk-pixbuf,
  librsvg,
  withConfigtool ? true,
  addons ? [ ],
}:

let
  loadersCache = "${lib.getLib librsvg}/${gdk-pixbuf.binaryDir}/loaders.cache";
  extraLdLibraries = lib.unique (lib.flatten (map (addon: addon.extraLdLibraries or [ ]) addons));
in
symlinkJoin {
  pname = "fcitx5-with-addons";
  inherit (fcitx5) version;

  paths = lib.unique (
    [
      fcitx5
      fcitx5-qt
      fcitx5-gtk
    ]
    ++ lib.optional withConfigtool fcitx5-configtool
    ++ addons
  );

  nativeBuildInputs = [ makeBinaryWrapper ];

  postBuild = ''
    test -s "${loadersCache}"
    wrapProgram "$out/bin/fcitx5" \
      --set GDK_PIXBUF_MODULE_FILE "${loadersCache}" \
      --prefix FCITX_ADDON_DIRS : "$out/lib/fcitx5" \
      --suffix XDG_DATA_DIRS : "$out/share" \
      --suffix PATH : "$out/bin" ${
        lib.optionalString (extraLdLibraries != [ ]) ''
          --suffix LD_LIBRARY_PATH : "${lib.makeLibraryPath extraLdLibraries}"
        ''
      }

    ${lib.optionalString withConfigtool ''
      wrapProgram "$out/bin/fcitx5-config-qt" \
        --prefix FCITX_ADDON_DIRS : "$out/lib/fcitx5" \
        --suffix XDG_DATA_DIRS : "$out/share"
    ''}

    # Launch the wrapped daemon through desktop, autostart and D-Bus activation.
    for file in ${fcitx5}/{share/applications/*.desktop,etc/xdg/autostart/*.desktop,share/dbus-1/services/*.service}; do
      if grep -Fq '${fcitx5}' "$file"; then
        target="$out/''${file#${fcitx5}/}"
        rm "$target"
        substitute "$file" "$target" --replace-fail '${fcitx5}' "$out"
      fi
    done
  '';

  passthru.ekapkgs-update.skip = true;

  meta = fcitx5.meta // {
    description = "Fcitx 5 input method framework with optional add-ons";
  };
}
