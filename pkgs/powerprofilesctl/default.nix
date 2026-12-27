{
  lib,
  symlinkJoin,
  makeBinaryWrapper,
  power-profiles-daemon,
  python3,
  glib,
}:

let
  python = python3.withPackages (ps: [ ps.pygobject3 ]);
in
symlinkJoin {
  pname = "powerprofilesctl";
  inherit (power-profiles-daemon) version;

  # Keep the daemon, D-Bus activation, policy and systemd unit together so
  # this can also be selected as services.power-profiles-daemon.package.
  paths = [ power-profiles-daemon ];

  nativeBuildInputs = [ makeBinaryWrapper ];

  postBuild = ''
    rm "$out/bin/powerprofilesctl"
    makeBinaryWrapper ${lib.getExe python} "$out/bin/powerprofilesctl" \
      --add-flag ${lib.getExe power-profiles-daemon} \
      --prefix GI_TYPELIB_PATH : "${lib.getLib glib}/lib/girepository-1.0"
  '';

  passthru.ekapkgs-update.skip = true;

  meta = power-profiles-daemon.meta // {
    description = "Power Profiles daemon with the PyGObject-enabled powerprofilesctl client";
  };
}
