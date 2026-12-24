# How EkaOS differs from NixOS

EkaOS uses the NixOS module system and keeps most NixOS option names, so
NixOS configurations and modules mostly carry over. This file collects the
places where they don't: deliberate design differences, renamed options,
and features that behave differently. Read it before porting a NixOS
module (see also [services/AGENTS.md](../services/AGENTS.md)).

## Configuration model

- **No user-facing `systemd.*` namespace.** Machine configurations define
  services through the cross-platform `services.<name>` interface, with
  systemd-specific settings under `services.<name>.systemd`. The
  `systemd.services`/`sockets`/`timers`/`targets`/`slices` options exist,
  but as plumbing for EkaOS's own modules and modules ported from NixOS.
- **Several service managers.** `system.build.toplevel` uses systemd by
  default. `system.build.systemd`, `system.build.runit` and
  `system.build.launchd` build the same configuration for other service
  managers, so cross-platform options must not assume systemd.
- **`switch-to-configuration` only installs the boot loader and runs
  activation.** It accepts `switch`, `boot`, `test` and `dry-activate` as
  NixOS does, but it does not stop, start or restart units. Use
  `ekapkgs system switch` for that.
- **Assertions and warnings** are enforced when `system.build.toplevel` is
  evaluated, as in NixOS. `system.checks` (built with the system, not part
  of it) and `system.extraDependencies` (part of the closure, recorded in
  `$out/extra-dependencies/paths`) behave as in NixOS.

## Renamed options

| NixOS | EkaOS |
|---|---|
| `systemd.services.<name>.<opt>` (in a machine config) | `services.<name>.systemd.<opt>` |
| `systemd.services.nix-daemon.*` | `services.nix-daemon.*` |
| `systemd.tmpfiles.rules` / `systemd.tmpfiles.settings` | `tmpfiles.rules` (structured, see below) |
| `systemd.tmpfiles.packages` | `tmpfiles.packages` |
| `users.users.<name>.home` | `users.users.<name>.homeDirectory` |
| `zramSwap.enable` | `swap.zram.enable` |
| `networking.dhcpcd.enable` | `services.dhcpcd.enable` |
| `queued-build-hook.*` | `services.queued-build-hook.*` |
| `services.openssh.settings.PasswordAuthentication` | `services.openssh.settings.passwordAuthentication` |
| `networking.interfaces.<n>.ipv{4,6}.routes.*.options` (any ip-route attribute) | the same, limited to `metric`, `table`, `src`, `scope`, `protocol`, `mtu`, `advmss`, `initcwnd`, `initrwnd`, `quickack`, `fastopen_no_cookie`, `onlink` |

`users.users.<name>.home` is not an alias: in EkaOS it holds that user's
home environment (packages, files, session variables; see
`ekaos/modules/home/bridge.nix`).

## tmpfiles

There is no `systemd.tmpfiles`. File and directory state is declared with
service-manager agnostic, structured rules. They are rendered to
tmpfiles.d(5) on systemd (as `/etc/tmpfiles.d/00-ekaos.conf`, ahead of
package snippets) and run as shell during activation everywhere.

```nix
tmpfiles.rules = [
  { type = "directory"; path = "/var/lib/foo"; mode = "0750"; user = "foo"; group = "foo"; }
  { type = "symlink"; path = "/run/foo"; target = "${pkg}"; replace = true; }
];
tmpfiles.packages = [ pkgs.colord ]; # ships lib/tmpfiles.d/*.conf
```

| NixOS tmpfiles line | EkaOS rule |
|---|---|
| `d PATH MODE USER GROUP AGE` | `{ type = "directory"; path; mode; user; group; age; }` |
| `f PATH … - CONTENT` / `f+` | `{ type = "file"; content; }` / add `replace = true;` |
| `w PATH … - CONTENT` | `{ type = "write"; content; }` |
| `L PATH - - - - TARGET` / `L+` | `{ type = "symlink"; target; }` / add `replace = true;` |
| `C PATH - - - - SOURCE` / `C+` | `{ type = "copy"; source; }` / add `replace = true;` |
| `r PATH` / `R PATH` | `{ type = "remove"; }` / add `recursive = true;` |
| `z PATH MODE USER GROUP` / `Z` | `{ type = "permissions"; … }` / `{ type = "recursive-permissions"; … }` |
| `x PATH` | `{ type = "exclude"; }` |

- Values are literal. Paths and arguments are escaped, so spaces, newlines
  and `%` need no quoting, and specifiers such as `%h` are not expanded.
- An unset `mode`, `user` or `group` keeps the default: 0755 for created
  directories, 0644 for created files, root ownership, and "unchanged" for
  permission rules.
- The shell fallback ignores `age` and `exclude` (there is no periodic
  cleanup without systemd-tmpfiles), and `tmpfiles.packages` only takes
  effect with systemd.

## systemd units (for ported modules)

- **Packaged units are extended, not replaced.** As in NixOS, a
  `systemd.services.<name>` entry (or socket/timer/slice) whose unit is
  already shipped by a `systemd.packages` package, or by systemd itself,
  becomes `<unit>.d/overrides.conf`. Set `overrideStrategy = "asDropin"`
  to always write a drop-in. List-valued keys add to the packaged unit, so
  reset them with `[ "" … ]`.
- systemd's own units are linked into each generation's unit tree, as
  NixOS does.
- Unit values render as in NixOS: booleans as `true`/`false`, lists as
  repeated keys, `null` drops the key. `path` accepts packages and plain
  directories.
- `enableStrictShellChecks` (global and per service) is supported.
- **Unit scripts do not run with `set -e`** unless strict shell checks are
  enabled. NixOS prepends `set -e` to `script`, `preStart` and the other
  lifecycle scripts. Ported scripts that rely on errexit must set it
  themselves.
- Switch-engine settings for units EkaOS does not generate go in
  `systemd.switchOverrides."<unit>"` (NixOS: `X-…` keys on the unit).
  Timers use `onlyManualStart` instead of `X-OnlyManualStart`.

## Module arguments and lib

- `utils` is NixOS's `nixos/lib/utils.nix` without `systemdUtils` (EkaOS's
  unit options are its own) and without `binfmtMagics`.
- Modules get a `lib` with backfills for newer lib functions the pinned
  corepkgs lib lacks (currently `lib.types.externalPath`); see
  `ekaos/lib/lib-compat.nix`.
- `nixosTests` do not exist. Tests are `pkgs.ekaosTests` (built with
  `pkgs.ekaosTest`), and package `passthru.tests` references to NixOS tests
  are commented out with `# TODO(ekaos)`.

## Packages

ekapkgs evaluates with nixpkgs aliases disabled, so modules must use
canonical package names: `grep`, not `gnugrep`; `linux.pkgs` for kernel
packages; `gstreamer` for `gst_all_1`; and `docbook-xml-dtd.v4_5` for
`docbook_xml_dtd_45`.

## Users and groups

- **Every system user and group needs a static id.** An assertion fails for
  system accounts without one. Ids live in `ekaos/modules/misc/ids.nix`:
  NixOS's number where it has one, otherwise one from 900 upward.
- Account files are generated at activation, keeping ids and passwords
  that already exist (as NixOS's update-users-groups does).
- SSH authorized keys are installed to `/etc/ssh/authorized_keys.d/<name>`
  when `services.openssh` is enabled. A user's `~/.ssh/authorized_keys` is
  never written.

## Hardware

- **Facter drives hardware defaults.** `hardware.facter.detected.<x>.enable`
  defaults from the hardware report, and each detection applies `mkDefault`
  settings to the regular module, so explicit configuration always wins.
  Detections are off in VMs where they only make sense on bare metal.
- Facter turns on `hardware.nvidia` for bare-metal NVIDIA GPUs and picks
  `hardware.nvidia.open` from the GPU generation (Turing and newer use the
  open module). nixpkgs' facter module does not enable NVIDIA.
- SMBIOS product matching reads `smbios.system.product` and falls back to
  `product_name`.
- `/etc/udev/hwdb.bin` is compiled from systemd, `services.udev.packages`
  and `services.udev.extraHwdb`.
- The firewall is nftables-only. `connectionTrackingModules` and
  `autoLoadConntrackHelpers` only load kernel modules, as in NixOS.

## Service-specific differences

- **ACME:** `security.acme` follows current NixOS. In addition,
  `security.acme.enable` requests certificates for port-contract hosts with
  `tls.acme = true`, and `acme-finished-<cert>.target` is still generated
  for configurations written against older NixOS. The old `email`,
  `server` and `renewDays` options are renamed (with a warning) to
  `defaults.email`, `defaults.server` and `defaults.validMinDays`.
- **nginx** is defined through `services.nginx` with unit settings under
  `services.nginx.systemd`. `virtualHosts.<name>.serverName` defaults to the
  attribute name. There is no `nginx-config-reload` service: certificate
  renewal reloads nginx with SIGHUP through `reloadServices`. Several
  less common NixOS options (`statusPage`, QUIC/HTTP3, `streamConfig`,
  `proxyCachePath`, …) are not implemented yet.
- **logrotate:** the `mail` directive needs `services.logrotate.mailCommand`
  because mailutils is not packaged. NixOS hardcodes mailutils.
- **apache-httpd:** no PHP module (use php-fpm), no mod_auth_mellon, and no
  mod_systemd, so the unit is `Type=simple`.
