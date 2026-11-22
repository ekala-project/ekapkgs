# nix-ld — run unpatched dynamically linked binaries
#
# Puts nix-ld where the FHS dynamic linker is expected (e.g.
# /lib64/ld-linux-x86-64.so.2). nix-ld execs the real linker from NIX_LD
# with NIX_LD_LIBRARY_PATH as the library path, so prebuilt binaries
# (language servers, vendor tools, pip/npm wheels) run unmodified.
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.programs.nix-ld;

  # Stable paths under the current system profile, so the /lib64 link and
  # the session variables never point at a garbage-collected store path
  shareDir = "/run/current-system/sw/share/nix-ld";

  libraries = pkgs.buildEnv {
    name = "nix-ld-libraries";
    paths = map getLib cfg.libraries;
    pathsToLink = [ "/lib" ];
    ignoreCollisions = true;
  };

  nixLdEnv = pkgs.runCommand "nix-ld-env" { } ''
    mkdir -p $out/share/nix-ld/lib $out/share/nix-ld/libexec
    for f in ${libraries}/lib/*; do
      ln -s "$f" $out/share/nix-ld/lib/
    done
    ln -sf ${pkgs.stdenv.cc.bintools.dynamicLinker} $out/share/nix-ld/lib/ld.so
    ln -s ${cfg.package}/libexec/nix-ld $out/share/nix-ld/libexec/nix-ld
  '';

  ldPath = cfg.package.ldPath;
in

{
  options.programs.nix-ld = {
    enable = mkEnableOption "nix-ld, to run unpatched dynamically linked binaries";

    package = mkOption {
      type = types.package;
      default = pkgs.nix-ld;
      defaultText = literalExpression "pkgs.nix-ld";
      description = "The nix-ld package to use.";
    };

    libraries = mkOption {
      type = types.listOf types.package;
      default = with pkgs; [
        zlib
        zstd
        stdenv.cc.cc
        curl
        openssl
        attr
        libssh
        bzip2
        libxml2
        acl
        libsodium
        util-linux
        xz
        systemd
      ];
      defaultText = literalExpression "common libraries used by prebuilt binaries";
      example = literalExpression "with pkgs; [ glib libGL ]";
      description = ''
        Libraries made available to unpatched binaries through
        NIX_LD_LIBRARY_PATH. Setting this replaces the default list.
      '';
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = [ nixLdEnv ];

    tmpfiles.rules = [
      {
        type = "directory";
        path = dirOf ldPath;
        mode = "0755";
        user = "root";
        group = "root";
      }
      {
        type = "symlink";
        path = ldPath;
        target = "${shareDir}/libexec/nix-ld";
      }
    ];

    environment.variables = {
      NIX_LD = "${shareDir}/lib/ld.so";
      NIX_LD_LIBRARY_PATH = "${shareDir}/lib";
    };
  };
}
