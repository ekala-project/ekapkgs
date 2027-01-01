# List of base EkaOS modules
# These are loaded for every system configuration
[
  # Boot modules
  ./boot/kernel.nix
  ./boot/initrd.nix
  ./boot/stage-2.nix
  ./boot/systemd-boot.nix
  ./boot/grub.nix
  ./boot/modprobe.nix
  ./boot/zfs.nix
  ./boot/grow-partition.nix
  ./boot/swraid.nix
  ./boot/crash-dump.nix
  ./boot/ab-boot.nix
  ./boot/ab-slot-status.nix
  ./boot/bootspec.nix
  ./boot/containers.nix
  ./boot/kexec.nix
  ./boot/plymouth.nix
  ./boot/binfmt.nix
  ./boot/zswap.nix

  # Hardware
  ./hardware/firmware.nix
  ./hardware/graphics.nix
  ./hardware/facter
  ./hardware/cpu.nix
  ./hardware/hackrf.nix
  ./hardware/infiniband.nix
  ./hardware/ipu6.nix
  ./hardware/ipu7.nix
  ./hardware/ledger.nix
  ./hardware/logitech.nix
  ./hardware/network/intel-2200bg.nix
  ./hardware/nitrokey.nix
  ./hardware/nvidia.nix
  ./hardware/onlykey
  ./hardware/rtl-sdr.nix
  ./hardware/system-76.nix
  ./hardware/trackpoint.nix
  ./hardware/sensor/iio.nix
  ./hardware/xpadneo.nix
  ./hardware/xpad-noone.nix
  ./hardware/new-lg4ff.nix
  ./hardware/mcelog.nix
  ./hardware/usb-modeswitch.nix
  ./hardware/sata.nix
  ./hardware/uinput.nix
  ./hardware/iosched.nix
  ./hardware/libftdi.nix
  ./hardware/libjaylink.nix
  ./hardware/acpilight.nix
  ./hardware/brillo.nix
  ./hardware/video/intel-gpu-tools.nix
  ./hardware/sensor/hddtemp.nix
  ./hardware/pcmcia.nix
  ./hardware/usb-storage.nix
  ./hardware/cpu/x86-msr.nix
  ./hardware/cpu/amd-sev.nix
  ./hardware/cpu/intel-sgx.nix
  ./hardware/cpu/amd-ryzen-smu.nix
  ./hardware/gpgsmartcards.nix
  ./hardware/all-hardware.nix
  ./hardware/printers.nix
  ./hardware/steam-hardware.nix
  ./hardware/tuxedo-drivers.nix
  ./hardware/video/switcheroo-control.nix
  ./services/hardware/sane.nix

  # System modules
  ./system/toplevel.nix
  ./system/pins.nix
  ./system/package-manifest.nix
  ./system/activation.nix
  ./system/switch-units.nix
  ./system/etc.nix
  ./system/logind.nix

  # Tasks
  ./tasks/filesystems.nix
  ./tasks/swap.nix
  ./tasks/timers.nix
  ./tasks/tmpfiles.nix

  # Config modules
  ./config/users-groups.nix
  ./config/locale.nix
  ./config/fonts.nix
  ./config/power.nix
  ./config/kernel-profile.nix
  ./config/xdg/mime.nix
  ./config/xdg/icons.nix
  ./config/xdg/autostart.nix
  ./config/xdg/menus.nix
  ./config/xdg/sounds.nix
  ./config/xdg/portal.nix
  ./config/xdg/terminal-exec.nix
  ./config/shell-environment.nix
  ./config/systemd-units.nix
  ./config/sysctl.nix
  ./config/nsswitch.nix
  ./config/coredump.nix
  ./config/nix-daemon.nix
  ./config/nixpkgs.nix
  ./config/user-services.nix

  # Home configuration (top-level home.* namespace)
  ./home/options.nix
  ./home/build.nix
  ./home/bridge.nix
  ./home/programs/bash.nix
  ./home/programs/git.nix
  ./home/programs/ssh.nix
  ./home/programs/gpg-agent.nix
  ./networking.nix
  ./network-interfaces.nix
  ./networking/firewall.nix
  ./networking/nat.nix
  ./networking/nftables.nix
  ./networking/iproute2.nix
  ./networking/dns-zones.nix
  ./networking/port-contracts.nix
  ./networking/wireguard.nix

  # Security modules
  ./security/pam.nix
  ./security/wrappers
  ./security/sudo.nix
  ./security/acme.nix
  ./security/audit.nix
  ./security/hardening.nix
  ./security/polkit.nix

  # Language modules
  ./languages/bun.nix
  ./languages/c.nix
  ./languages/clojure.nix
  ./languages/cplusplus.nix
  ./languages/crystal.nix
  ./languages/cue.nix
  ./languages/deno.nix
  ./languages/dotnet.nix
  ./languages/elixir.nix
  ./languages/erlang.nix
  ./languages/fortran.nix
  ./languages/gawk.nix
  ./languages/gleam.nix
  ./languages/go.nix
  ./languages/guile.nix
  ./languages/hare.nix
  ./languages/haskell.nix
  ./languages/idris.nix
  ./languages/java.nix
  ./languages/javascript.nix
  ./languages/jsonnet.nix
  ./languages/julia.nix
  ./languages/kotlin.nix
  ./languages/lobster.nix
  ./languages/lean.nix
  ./languages/lua.nix
  ./languages/nim.nix
  ./languages/nix.nix
  ./languages/nodejs.nix
  ./languages/ocaml.nix
  ./languages/odin.nix
  ./languages/opentofu.nix
  ./languages/perl.nix
  ./languages/php.nix
  ./languages/pkl.nix
  ./languages/purescript.nix
  ./languages/python.nix
  ./languages/racket.nix
  ./languages/raku.nix
  ./languages/r-lang.nix
  ./languages/ruby.nix
  ./languages/rust.nix
  ./languages/scala.nix
  ./languages/shell.nix
  ./languages/sml.nix
  ./languages/solidity.nix
  ./languages/tcl.nix
  ./languages/terraform.nix
  ./languages/texlive.nix
  ./languages/typst.nix
  ./languages/typescript.nix
  ./languages/unison.nix
  ./languages/vala.nix
  ./languages/vlang.nix
  ./languages/zig.nix

  # Program modules
  ./programs/dconf.nix
  ./programs/git.nix

  # Service modules
  ./services/dbus.nix
  ./services/getty.nix
  ./services/crond.nix
  ./services/fstrim.nix
  ./services/resolved.nix
  ./services/timesyncd.nix
  ./services/journald.nix
  ./services/earlyoom.nix
  ./services/printing.nix
  ./services/stubs.nix
  ./services/queued-build-hook.nix
  ./services/networking/dhcpcd.nix
  ./services/networking/sshd.nix
  ./services/networking/bind.nix
  ./services/networking/unbound.nix
  ./services/networking/networkmanager.nix
  ./services/networking/dnsmasq.nix
  ./services/networking/modemmanager.nix
  ./services/networking/pppd.nix
  ./services/networking/nginx.nix
  ./services/networking/reverse-proxy.nix
  ./services/databases/postgresql.nix
  ./services/databases/redis.nix

  ./services/hardware/bolt.nix
  ./services/hardware/power-profiles-daemon.nix
  ./services/hardware/thermald.nix
  ./services/hardware/fwupd.nix
  ./services/hardware/fprintd.nix
  ./services/hardware/udev.nix

  # Service management
  ./services.nix # Cross-platform service definitions
  # Service manager implementations (opt-in via enable options)
  ./service-managers/systemd.nix
  ./service-managers/runit.nix
  ./service-managers/launchd.nix
  ./service-managers/rcd.nix

  # Monitoring
  ./monitoring/prometheus-scrape.nix
  ./services/monitoring/do-agent.nix
  ./services/monitoring/prometheus.nix

  # Installer
  ./installer/iso-image.nix

  # Miscellaneous
  ./misc/assertions.nix # Assertion checking
  ./misc/ids.nix # Static ids of the accounts modules create
  ./misc/utils.nix # The NixOS `utils` module argument
  ./misc/defaults.nix # System defaults (including default service manager)

  # Virtualisation
  ./virtualisation/qemu-guest-agent.nix
  ./virtualisation/qemu-vm.nix
  ./virtualisation/podman.nix
  ./virtualisation/docker.nix
  ./virtualisation/libvirtd.nix
  ./virtualisation/containers.nix

  # ---- Desktop, application and service modules (formerly ekapkgs-only) ----
  ./programs/alacritty.nix
  ./programs/atop.nix
  ./programs/atuin.nix
  ./programs/bat.nix
  ./programs/bemenu.nix
  ./programs/broot.nix
  ./programs/btop.nix
  ./programs/ddclient.nix
  ./programs/delta.nix
  ./programs/difftastic.nix
  ./programs/direnv.nix
  ./programs/dnscrypt-proxy.nix
  ./programs/dnsmasq.nix
  ./programs/dunst.nix
  ./programs/earlyoom.nix
  ./programs/eza.nix
  ./programs/firejail.nix
  ./programs/fish.nix
  ./programs/freetds.nix
  ./programs/fzf.nix
  ./programs/greetd.nix
  ./programs/helix.nix
  ./programs/htop.nix
  ./programs/hyprland.nix
  ./programs/hyprlock.nix
  ./programs/hyprpaper.nix
  ./programs/hyprpicker.nix
  ./programs/i3lock.nix
  ./programs/i3.nix
  ./programs/irssi.nix
  ./programs/kanshi.nix
  ./programs/lazygit.nix
  ./programs/less.nix
  ./programs/lf.nix
  ./programs/lynx.nix
  ./programs/mako.nix
  ./programs/mcfly.nix
  ./programs/micro.nix
  ./programs/mise.nix
  ./programs/msmtp.nix
  ./programs/mutt.nix
  ./programs/ncmpcpp.nix
  ./programs/nix-ld.nix
  ./programs/newsboat.nix
  ./programs/nnn.nix
  ./programs/oh-my-posh.nix
  ./programs/pass.nix
  ./programs/picom.nix
  ./programs/polybar.nix
  ./programs/privoxy.nix
  ./programs/ranger.nix
  ./programs/redshift.nix
  ./programs/ripgrep.nix
  ./programs/rofi.nix
  ./programs/rush.nix
  ./programs/rxvt-unicode.nix
  ./programs/screen.nix
  ./programs/smartmontools.nix
  ./programs/ssh.nix
  ./programs/sshguard.nix
  ./programs/starship.nix
  ./programs/steam.nix
  ./programs/swaylock.nix
  ./programs/sxhkd.nix
  ./programs/tack.nix
  ./programs/tofi.nix
  ./programs/topgrade.nix
  ./programs/vim.nix
  ./programs/vivid.nix
  ./programs/way-displays.nix
  ./programs/wofi.nix
  ./programs/xwayland.nix
  ./programs/yazi.nix
  ./programs/ydotool.nix
  ./programs/zoxide.nix
  ./programs/zsh.nix

  # Config
  ./config/xdg/portals/wlr.nix

  # Services
  ./services/accounts-daemon.nix
  ./services/alsa.nix
  ./services/at-spi2-core.nix
  ./services/colord.nix
  ./services/evolution-data-server.nix
  ./services/gcr-ssh-agent.nix
  ./services/gdm.nix
  ./services/glib-networking.nix
  ./services/gnome.nix
  ./services/gnome-browser-connector.nix
  ./services/gnome-initial-setup.nix
  ./services/gnome-keyring.nix
  ./services/gnome-online-accounts.nix
  ./services/gnome-remote-desktop.nix
  ./services/gnome-settings-daemon.nix
  ./services/gnome-software.nix
  ./services/gnome-user-share.nix
  ./services/gvfs.nix
  ./services/hypridle.nix
  ./services/hyprland.nix
  ./services/jack.nix
  ./services/kubo.nix
  ./services/lightdm.nix
  ./services/localsearch.nix
  ./services/ollama.nix
  ./services/pipewire.nix
  ./services/plex.nix
  ./services/sddm.nix
  ./services/sushi.nix
  ./services/syncthing.nix
  ./services/tailscale.nix
  ./services/tinysparql.nix
  ./services/transmission.nix
  ./services/xserver.nix
  ./home/programs/zsh.nix
  ./home/programs/fish.nix
  ./home/programs/tmux.nix
  ./home/programs/kitty.nix
  ./home/programs/foot.nix
  ./home/programs/ghostty.nix
  ./home/programs/wezterm.nix
  ./home/programs/emacs.nix
  ./home/programs/neomutt.nix
  ./home/programs/mpv.nix
  ./home/programs/zathura.nix
  ./home/services/dunst.nix
  ./home/services/mako.nix
  ./home/services/gammastep.nix
  ./home/services/darkman.nix
  ./home/services/udiskie.nix
  ./home/services/cliphist.nix
  ./home/services/mpd.nix

  # ---- Ported from unmerged ekapkgs branches ----
  # Monitoring
  ./services/monitoring/grafana.nix
  ./services/monitoring/prometheus/default.nix
  ./services/monitoring/prometheus/alertmanager.nix
  ./services/monitoring/prometheus/exporters.nix
  # Web
  ./services/caddy.nix
  ./services/ekapkgs-serve.nix
  # System and desktop services
  ./services/blueman.nix
  ./services/brltty.nix
  ./services/dsearch.nix
  ./services/fail2ban.nix
  ./services/geoclue2.nix
  ./services/gpsd.nix
  ./services/input-remapper.nix
  ./services/iwd.nix
  ./services/keyd.nix
  ./services/logiops.nix
  ./services/packagekit.nix
  ./services/realmd.nix
  ./services/snapper.nix
  ./services/wpa_supplicant.nix
  ./services/yubikey-touch-detector.nix
  # Programs
  ./programs/autorandr.nix
  ./programs/openfortivpn.nix
  ./programs/seahorse.nix
  ./programs/xfconf.nix
  # Home programs/services
  ./home/programs/alacritty.nix
  ./home/programs/neovim.nix
  ./home/programs/obs-studio.nix
  ./home/programs/vscode.nix
  ./home/programs/waybar.nix
  ./home/programs/xdg.nix
  ./home/services/postgresql.nix

  # ---- Ported from NixOS ----
  # backup
  ./services/backup/bacula.nix
  ./services/backup/borgmatic.nix
  ./services/backup/btrbk.nix
  ./services/backup/duplicity.nix
  ./services/backup/libvirtd-autosnapshot.nix
  ./services/backup/mysql-backup.nix
  ./services/backup/pgbackrest.nix
  ./services/backup/postgresql-backup.nix
  ./services/backup/postgresql-wal-receiver.nix
  ./services/backup/restic-rest-server.nix
  ./services/backup/rsnapshot.nix
  ./services/backup/tarsnap.nix
  ./services/backup/znapzend.nix
  ./services/backup/zrepl.nix
  # databases
  ./services/databases/cassandra.nix
  ./services/databases/cockroachdb.nix
  ./services/databases/dgraph.nix
  ./services/databases/etcd.nix
  ./services/databases/ferretdb.nix
  ./services/databases/firebird.nix
  ./services/databases/hbase-standalone.nix
  ./services/databases/influxdb.nix
  ./services/databases/memcached.nix
  ./services/databases/monetdb.nix
  ./services/databases/mysql.nix
  ./services/databases/neo4j.nix
  ./services/databases/openldap.nix
  ./services/databases/opentsdb.nix
  ./services/databases/pgbouncer.nix
  ./services/databases/postgres-websockets.nix
  ./services/databases/postgrest.nix
  ./services/databases/rethinkdb.nix
  ./services/databases/surrealdb.nix
  ./services/databases/victorialogs.nix
  ./services/databases/victoriametrics.nix
  # logging
  ./services/logging/logrotate.nix
  # mail
  ./services/mail/mail.nix
  # monitoring
  ./services/monitoring/apcupsd.nix
  ./services/monitoring/arbtt.nix
  ./services/monitoring/below.nix
  ./services/monitoring/cadvisor.nix
  ./services/monitoring/certspotter.nix
  ./services/monitoring/fusion-inventory.nix
  ./services/monitoring/gatus.nix
  ./services/monitoring/glances.nix
  ./services/monitoring/goss.nix
  ./services/monitoring/hdaps.nix
  ./services/monitoring/incron.nix
  ./services/monitoring/kapacitor.nix
  ./services/monitoring/loki.nix
  ./services/monitoring/mimir.nix
  ./services/monitoring/monit.nix
  ./services/monitoring/munin.nix
  ./services/monitoring/nagios.nix
  ./services/monitoring/prometheus/alertmanager-irc-relay.nix
  ./services/monitoring/prometheus/pushgateway.nix
  ./services/monitoring/pyroscope.nix
  ./services/monitoring/smartd.nix
  ./services/monitoring/snmpd.nix
  ./services/monitoring/sysstat.nix
  ./services/monitoring/telegraf.nix
  ./services/monitoring/thanos.nix
  ./services/monitoring/tuptime.nix
  ./services/monitoring/vnstat.nix
  ./services/monitoring/zabbix-agent.nix
  # security
  ./services/security/cfssl.nix
  ./services/security/clamav.nix
  ./services/security/crowdsec/default.nix
  ./services/security/endlessh.nix
  ./services/security/haveged.nix
  ./services/security/infnoise.nix
  ./services/security/jitterentropy-rngd.nix
  ./services/security/munge.nix
  ./services/security/oauth2-proxy-nginx.nix
  ./services/security/oauth2-proxy.nix
  ./services/security/openbao.nix
  ./services/security/physlock.nix
  ./services/security/reaction.nix
  ./services/security/sshguard.nix
  ./services/security/step-ca.nix
  ./services/security/tang.nix
  ./services/security/tor.nix
  ./services/security/torify.nix
  ./services/security/torsocks.nix
  ./services/security/usbguard.nix
  ./services/security/vaultwarden/default.nix
  ./services/security/yubikey-agent.nix
  # web-servers
  ./services/web-servers/agate.nix
  ./services/web-servers/apache-httpd/default.nix
  ./services/web-servers/darkhttpd.nix
  ./services/web-servers/garage.nix
  ./services/web-servers/hitch/default.nix
  ./services/web-servers/keter/default.nix
  ./services/web-servers/lighttpd/default.nix
  ./services/web-servers/mighttpd2.nix
  ./services/web-servers/phpfpm/default.nix
  ./services/web-servers/static-web-server.nix
  ./services/web-servers/traefik.nix
  ./services/web-servers/ttyd.nix
  ./services/web-servers/uwsgi.nix
]
