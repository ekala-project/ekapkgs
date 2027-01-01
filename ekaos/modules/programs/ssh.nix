# System-wide SSH client configuration
#
# Currently manages the global known hosts file, /etc/ssh/ssh_known_hosts,
# which the OpenSSH client reads by default (GlobalKnownHostsFile).
#
# Usage:
#   programs.ssh.knownHosts = {
#     myhost = {
#       extraHostNames = [ "myhost.example.com" "10.0.0.5" ];
#       publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAA...";
#     };
#     "*.example.com" = {
#       certAuthority = true;
#       publicKeyFile = ./example-ca.pub;
#     };
#   };
{
  config,
  lib,
  ...
}:

with lib;

let
  cfg = config.programs.ssh;

  knownHostOpts =
    { name, config, ... }:
    {
      options = {
        certAuthority = mkOption {
          type = types.bool;
          default = false;
          description = ''
            Whether this is a certificate authority key
            (`@cert-authority`) trusted to sign host keys for the host
            names.
          '';
        };

        hostNames = mkOption {
          type = types.listOf types.str;
          default = [ name ] ++ config.extraHostNames;
          defaultText = literalExpression "[ name ] ++ config.extraHostNames";
          description = ''
            Host names and patterns the key is valid for. Defaults to
            the attribute name plus extraHostNames.
          '';
        };

        extraHostNames = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = "Host names added to the default hostNames.";
        };

        publicKey = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAA...";
          description = "The public key, as found in the host's *.pub file.";
        };

        publicKeyFile = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = "File containing the public key. Used when publicKey is null.";
        };
      };
    };

  keyOf =
    h:
    if h.publicKey != null then
      h.publicKey
    else
      lib.removeSuffix "\n" (builtins.readFile h.publicKeyFile);

  knownHostsText = concatMapStrings (
    h:
    optionalString h.certAuthority "@cert-authority "
    + concatStringsSep "," h.hostNames
    + " "
    + keyOf h
    + "\n"
  ) (attrValues cfg.knownHosts);
in

{
  options.programs.ssh.knownHosts = mkOption {
    type = types.attrsOf (types.submodule knownHostOpts);
    default = { };
    description = ''
      Known host keys, written to /etc/ssh/ssh_known_hosts so that ssh
      clients trust them without a first-connection prompt.
    '';
  };

  config = mkIf (cfg.knownHosts != { }) {
    assertions = mapAttrsToList (name: h: {
      assertion = (h.publicKey == null) != (h.publicKeyFile == null);
      message = "programs.ssh.knownHosts.${name}: set exactly one of publicKey and publicKeyFile.";
    }) cfg.knownHosts;

    environment.etc."ssh/ssh_known_hosts" = {
      mode = "0444";
      text = knownHostsText;
    };
  };
}
