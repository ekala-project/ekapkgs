# services.mail: the system-wide sendmail wrapper.
#
# Ported from NixOS (nixos/modules/services/mail/mail.nix). An MTA or mail
# client module (e.g. programs.msmtp) sets sendmailSetuidWrapper, which is
# installed as security.wrappers.sendmail, i.e.
# ${config.security.wrapperDir}/sendmail (/run/wrappers/bin/sendmail).
{
  config,
  options,
  lib,
  ...
}:
let
  cfg = config.services.mail;
in
{
  options.services.mail = {
    sendmailSetuidWrapper = lib.mkOption {
      type = lib.types.nullOr options.security.wrappers.type.nestedTypes.elemType;
      default = null;
      internal = true;
      description = ''
        Configuration for the sendmail setuid wrapper.
      '';
    };
  };

  config = lib.mkIf (cfg.sendmailSetuidWrapper != null) {
    security.wrappers.sendmail = cfg.sendmailSetuidWrapper;
  };
}
