# Per-user SSH client configuration
#
# Extends home.users.<name> with structured SSH client options.
# Generates ~/.ssh/config from matchBlocks, global options, and
# extraConfig.
#
# ssh uses the first value it finds for each option, so the file is
# ordered from most to least specific: Host blocks (alphabetically),
# then Match blocks, then "Host *" blocks, and finally a trailing
# "Host *" section holding the global options and extraConfig.
#
# Usage:
#   home.users.alice.programs.ssh = {
#     enable = true;
#     matchBlocks = {
#       work = {
#         hostname = "dev.example.com";
#         user = "alice";
#         identityFile = "~/.ssh/work_ed25519";
#         forwardAgent = true;
#       };
#       "github.com" = {
#         identityFile = "~/.ssh/github_ed25519";
#       };
#     };
#     extraConfig = ''
#       VisualHostKey yes
#     '';
#   };
{ lib, pkgs, ... }:

let
  inherit (lib)
    mkOption
    mkEnableOption
    mkIf
    types
    concatStringsSep
    mapAttrsToList
    optional
    literalExpression
    partition
    ;

  boolToYesNo = b: if b then "yes" else "no";

  # Values for ControlMaster
  controlMasterType = types.nullOr (
    types.enum [
      "yes"
      "no"
      "ask"
      "auto"
      "autoask"
    ]
  );

  # SSH match block submodule
  matchBlockOpts =
    { name, ... }:
    {
      options = {
        host = mkOption {
          type = types.str;
          default = name;
          description = "Host pattern for this block. Defaults to the attribute name.";
        };

        match = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "host *.corp exec \"test -f ~/.vpn-up\"";
          description = ''
            Criteria for a `Match` block. When set, the block is written
            as `Match <criteria>` and `host` is ignored.
          '';
        };

        certificateFile = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "~/.ssh/id_ed25519-cert.pub";
          description = "Path to the user certificate for this host.";
        };

        sendEnv = mkOption {
          type = types.listOf types.str;
          default = [ ];
          example = [
            "LANG"
            "LC_*"
          ];
          description = "Environment variables to send to the server (SendEnv).";
        };

        setEnv = mkOption {
          type = types.attrsOf types.str;
          default = { };
          example = {
            TERM = "xterm-256color";
          };
          description = "Environment variables to set on the server (SetEnv).";
        };

        dynamicForwards = mkOption {
          type = types.listOf (
            types.submodule {
              options = {
                address = mkOption {
                  type = types.str;
                  default = "localhost";
                  description = "Bind address.";
                };
                port = mkOption {
                  type = types.port;
                  description = "Bind port.";
                };
              };
            }
          );
          default = [ ];
          example = literalExpression "[ { port = 1080; } ]";
          description = "SOCKS proxies (DynamicForward).";
        };

        controlMaster = mkOption {
          type = controlMasterType;
          default = null;
          description = "ControlMaster setting for this host.";
        };

        controlPath = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "ControlPath setting for this host.";
        };

        controlPersist = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "10m";
          description = "ControlPersist setting for this host.";
        };

        hostname = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "192.168.1.100";
          description = "Real hostname to connect to.";
        };

        user = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Username for this host.";
        };

        port = mkOption {
          type = types.nullOr types.port;
          default = null;
          description = "Port number.";
        };

        identityFile = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "~/.ssh/id_ed25519";
          description = "Path to the identity (private key) file.";
        };

        identitiesOnly = mkOption {
          type = types.nullOr types.bool;
          default = null;
          description = "Only use the specified identity file.";
        };

        forwardAgent = mkOption {
          type = types.nullOr types.bool;
          default = null;
          description = "Whether to forward the SSH agent.";
        };

        forwardX11 = mkOption {
          type = types.nullOr types.bool;
          default = null;
          description = "Whether to forward X11.";
        };

        proxyJump = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "bastion.example.com";
          description = "Host to use as a jump proxy.";
        };

        proxyCommand = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Command to use for proxying.";
        };

        localForwards = mkOption {
          type = types.listOf (
            types.submodule {
              options = {
                bind.port = mkOption {
                  type = types.nullOr types.port;
                  default = null;
                  description = "Bind port (for TCP forwards).";
                };
                bind.address = mkOption {
                  type = types.str;
                  default = "localhost";
                  description = "Bind address (for TCP) or socket path (for Unix socket forwards).";
                };
                host.port = mkOption {
                  type = types.nullOr types.port;
                  default = null;
                  description = "Host port (for TCP forwards).";
                };
                host.address = mkOption {
                  type = types.str;
                  default = "localhost";
                  description = "Host address (for TCP) or socket path (for Unix socket forwards).";
                };
              };
            }
          );
          default = [ ];
          description = ''
            Local port forwards. Supports both TCP (address:port) and
            Unix socket (path) forwards.
          '';
        };

        remoteForwards = mkOption {
          type = types.listOf (
            types.submodule {
              options = {
                bind.port = mkOption {
                  type = types.nullOr types.port;
                  default = null;
                  description = "Bind port (for TCP forwards).";
                };
                bind.address = mkOption {
                  type = types.str;
                  default = "localhost";
                  description = "Bind address (for TCP) or socket path (for Unix socket forwards).";
                };
                host.port = mkOption {
                  type = types.nullOr types.port;
                  default = null;
                  description = "Host port (for TCP forwards).";
                };
                host.address = mkOption {
                  type = types.str;
                  default = "localhost";
                  description = "Host address (for TCP) or socket path (for Unix socket forwards).";
                };
              };
            }
          );
          default = [ ];
          description = ''
            Remote port forwards. Supports both TCP (address:port) and
            Unix socket (path) forwards.
          '';
          example = literalExpression ''
            [
              # TCP forward
              { bind.address = "localhost"; bind.port = 8080;
                host.address = "localhost"; host.port = 80; }
              # Unix socket forward
              { bind.address = "/run/user/1000/gnupg/S.gpg-agent";
                host.address = "/run/user/1000/gnupg/S.gpg-agent.extra"; }
            ]
          '';
        };

        extraOptions = mkOption {
          type = types.attrsOf types.str;
          default = { };
          example = literalExpression ''
            {
              ServerAliveInterval = "60";
              ServerAliveCountMax = "3";
            }
          '';
          description = "Additional SSH options for this host as key-value pairs.";
        };
      };
    };

  # Format a single match block as SSH config text
  formatMatchBlock =
    block:
    let
      lines = [
        (if block.match != null then "Match ${block.match}" else "Host ${block.host}")
      ]
      ++ optional (block.hostname != null) "  HostName ${block.hostname}"
      ++ optional (block.user != null) "  User ${block.user}"
      ++ optional (block.port != null) "  Port ${toString block.port}"
      ++ optional (block.identityFile != null) "  IdentityFile ${block.identityFile}"
      ++ optional (block.certificateFile != null) "  CertificateFile ${block.certificateFile}"
      ++ optional (block.identitiesOnly != null) "  IdentitiesOnly ${boolToYesNo block.identitiesOnly}"
      ++ optional (block.forwardAgent != null) "  ForwardAgent ${boolToYesNo block.forwardAgent}"
      ++ optional (block.forwardX11 != null) "  ForwardX11 ${boolToYesNo block.forwardX11}"
      ++ optional (block.proxyJump != null) "  ProxyJump ${block.proxyJump}"
      ++ optional (block.proxyCommand != null) "  ProxyCommand ${block.proxyCommand}"
      ++ optional (block.controlMaster != null) "  ControlMaster ${block.controlMaster}"
      ++ optional (block.controlPath != null) "  ControlPath ${block.controlPath}"
      ++ optional (block.controlPersist != null) "  ControlPersist ${block.controlPersist}"
      ++ optional (block.sendEnv != [ ]) "  SendEnv ${concatStringsSep " " block.sendEnv}"
      ++
        optional (block.setEnv != { })
          "  SetEnv ${concatStringsSep " " (mapAttrsToList (k: v: "${k}=\"${v}\"") block.setEnv)}"
      ++ map (fwd: "  DynamicForward ${fwd.address}:${toString fwd.port}") block.dynamicForwards
      ++ map (
        fwd:
        let
          bind =
            if fwd.bind.port != null then "${fwd.bind.address}:${toString fwd.bind.port}" else fwd.bind.address;
          host =
            if fwd.host.port != null then "${fwd.host.address}:${toString fwd.host.port}" else fwd.host.address;
        in
        "  LocalForward ${bind} ${host}"
      ) block.localForwards
      ++ map (
        fwd:
        let
          bind =
            if fwd.bind.port != null then "${fwd.bind.address}:${toString fwd.bind.port}" else fwd.bind.address;
          host =
            if fwd.host.port != null then "${fwd.host.address}:${toString fwd.host.port}" else fwd.host.address;
        in
        "  RemoteForward ${bind} ${host}"
      ) block.remoteForwards
      ++ mapAttrsToList (k: v: "  ${k} ${v}") block.extraOptions;
    in
    concatStringsSep "\n" lines;

  sshOpts =
    { config, ... }:
    let
      cfg = config.programs.ssh;

      # Block order: specific Host patterns, Match blocks, then catch-alls
      blocks = lib.attrValues cfg.matchBlocks;
      isCatchAll = b: b.match == null && b.host == "*";
      split1 = partition (b: b.match == null && !isCatchAll b) blocks;
      split2 = partition (b: b.match != null) split1.wrong;
      orderedBlocks = split1.right ++ split2.right ++ split2.wrong;

      # Global options
      globalLines =
        optional (cfg.forwardAgent != null) "ForwardAgent ${boolToYesNo cfg.forwardAgent}"
        ++ optional (cfg.identitiesOnly != null) "IdentitiesOnly ${boolToYesNo cfg.identitiesOnly}"
        ++ optional (cfg.addKeysToAgent != null) "AddKeysToAgent ${cfg.addKeysToAgent}"
        ++ optional (cfg.hashKnownHosts != null) "HashKnownHosts ${boolToYesNo cfg.hashKnownHosts}"
        ++ optional (
          cfg.serverAliveInterval != null
        ) "ServerAliveInterval ${toString cfg.serverAliveInterval}"
        ++ optional (
          cfg.serverAliveCountMax != null
        ) "ServerAliveCountMax ${toString cfg.serverAliveCountMax}"
        ++ optional (cfg.compression != null) "Compression ${boolToYesNo cfg.compression}"
        ++ optional (cfg.controlMaster != null) "ControlMaster ${cfg.controlMaster}"
        ++ optional (cfg.controlPath != null) "ControlPath ${cfg.controlPath}"
        ++ optional (cfg.controlPersist != null) "ControlPersist ${cfg.controlPersist}"
        ++ optional (cfg.userKnownHostsFile != null) "UserKnownHostsFile ${cfg.userKnownHostsFile}";

      defaultsLines = map (l: "  ${l}") globalLines ++ optional (cfg.extraConfig != "") cfg.extraConfig;

      # Assemble full config
      sshConfigContent = concatStringsSep "\n" (
        [ "# Generated by ekaos home configuration. Do not edit." ]
        ++ [ "" ]

        # Includes
        ++ map (inc: "Include ${inc}") cfg.includes

        ++ optional (cfg.includes != [ ]) ""

        # Match blocks, most specific first
        ++ lib.intersperse "" (map formatMatchBlock orderedBlocks)

        # Global defaults last, so per-host values take precedence
        ++ optional (defaultsLines != [ ] && orderedBlocks != [ ]) ""
        ++ optional (defaultsLines != [ ]) "Host *"
        ++ defaultsLines

        ++ [ "" ]
      );
    in
    {
      options.programs.ssh = {
        enable = mkEnableOption "per-user SSH client configuration";

        package = mkOption {
          type = types.nullOr types.package;
          default = null;
          example = literalExpression "pkgs.openssh";
          description = ''
            SSH client package to install for this user. When null, the
            system ssh is used.
          '';
        };

        matchBlocks = mkOption {
          type = types.attrsOf (types.submodule matchBlockOpts);
          default = { };
          example = literalExpression ''
            {
              work = {
                hostname = "dev.example.com";
                user = "alice";
                identityFile = "~/.ssh/work_ed25519";
              };
            }
          '';
          description = "Per-host SSH client configuration blocks.";
        };

        forwardAgent = mkOption {
          type = types.nullOr types.bool;
          default = null;
          description = "Global ForwardAgent setting.";
        };

        identitiesOnly = mkOption {
          type = types.nullOr types.bool;
          default = null;
          description = "Global IdentitiesOnly setting.";
        };

        addKeysToAgent = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "yes";
          description = "AddKeysToAgent setting (yes, no, confirm, ask).";
        };

        hashKnownHosts = mkOption {
          type = types.nullOr types.bool;
          default = null;
          description = "Whether to hash hostnames in known_hosts.";
        };

        serverAliveInterval = mkOption {
          type = types.nullOr types.int;
          default = null;
          example = 60;
          description = "Seconds between keepalive messages.";
        };

        serverAliveCountMax = mkOption {
          type = types.nullOr types.int;
          default = null;
          example = 3;
          description = "Max keepalive messages before disconnect.";
        };

        compression = mkOption {
          type = types.nullOr types.bool;
          default = null;
          description = "Whether to enable compression.";
        };

        controlMaster = mkOption {
          type = controlMasterType;
          default = null;
          example = "auto";
          description = "Global ControlMaster setting (connection sharing).";
        };

        controlPath = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "~/.ssh/master-%r@%n:%p";
          description = "Global ControlPath setting.";
        };

        controlPersist = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "10m";
          description = "Global ControlPersist setting.";
        };

        userKnownHostsFile = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "~/.ssh/known_hosts ~/.ssh/known_hosts.d/*";
          description = "UserKnownHostsFile setting.";
        };

        includes = mkOption {
          type = types.listOf types.str;
          default = [ ];
          example = [ "~/.ssh/config.d/*" ];
          description = "Files to include in SSH config.";
        };

        extraConfig = mkOption {
          type = types.lines;
          default = "";
          description = ''
            Additional SSH config, placed in the trailing `Host *`
            section after the global options. Values here apply only
            where no earlier block has set them.
          '';
        };
      };

      config = mkIf cfg.enable {
        file.".ssh/config".text = sshConfigContent;
        packages = optional (cfg.package != null) cfg.package;
      };
    };
in

{
  options.home.users = mkOption {
    type = types.attrsOf (types.submodule sshOpts);
  };
}
