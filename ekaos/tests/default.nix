# EkaOS test suite
#
# Usage:
#   nix-build -A ekaosTests.simple
#   nix-build ekaos/tests -A pipewire

{
  pkgs ? import ../.. { },
}:

{
  # A/B boot partition test
  ab-boot = pkgs.ekaosTest ./ab-boot.nix;

  # GRUB on BIOS and UEFI
  grub = pkgs.ekaosTest ./grub.nix;

  # Basic boot test
  simple = pkgs.ekaosTest ./simple.nix;

  # Service management test
  service = pkgs.ekaosTest ./service.nix;

  # SQLite service test
  service-sqlite = pkgs.ekaosTest ./service-sqlite.nix;

  # HTTP server service test
  service-http = pkgs.ekaosTest ./service-http.nix;

  # Boot process test
  boot-process = pkgs.ekaosTest ./boot-process.nix;

  # Login functionality test (Phase 1)
  login = pkgs.ekaosTest ./login.nix;

  # Network and SSH test (Phase 2)
  network = pkgs.ekaosTest ./network.nix;

  # Two nodes on the shared test network
  multi-node = pkgs.ekaosTest ./multi-node.nix;

  # Port contracts (services.<name>.settings.ports -> listening port)
  port-contracts = pkgs.ekaosTest ./port-contracts.nix;

  # polkitd activation and authorization checks
  polkit = pkgs.ekaosTest ./polkit.nix;

  # ACME placeholder certificate, renewal units and nginx challenge serving
  acme-nginx = pkgs.ekaosTest ./acme-nginx.nix;

  # Critical MVP packages test (nano, cronie, timesyncd)
  critical-packages = pkgs.ekaosTest ./critical-packages.nix;

  # User services (users.services.*) module tests
  user-services = import ./user-services.nix { inherit pkgs; };

  # Home module tests (home.users namespace, eval-home, backward compat)
  home = import ./home.nix { inherit pkgs; };

  # Facter hardware auto-detection tests (pure eval, no VM)
  facter = import ./facter.nix { inherit pkgs; };

  # hardware.graphics /run/opengl-driver wiring (pure eval, no VM)
  graphics = (import ./graphics.nix { inherit pkgs; }).eval;

  # Assertion and warning enforcement (pure eval, no VM)
  assertions = import ./assertions.nix { inherit pkgs; };

  # Activation script framework: failing snippets, PATH, current-system (no VM)
  activation-script = import ./activation-script.nix { inherit pkgs; };

  # Lightweight boot tests (no disk image, 9p nix store)
  boot-to-multiuser = import ./boot-to-multiuser.nix { inherit pkgs; };

  # Account ids, passwords and imperative accounts across generations (no VM)
  users-groups = import ./users-groups.nix { inherit pkgs; };

  # Declarative unit enablement and unit directory reconciliation
  unit-enablement = import ./unit-enablement.nix { inherit pkgs; };

  # PipeWire multimedia service test
  pipewire = pkgs.ekaosTest ./pipewire.nix;

  # ALSA sound system test
  alsa = pkgs.ekaosTest ./alsa.nix;

  # JACK Audio Connection Kit test
  jack = pkgs.ekaosTest ./jack.nix;

  # Prometheus, node exporter and Grafana
  monitoring = pkgs.ekaosTest ./monitoring.nix;

  # Caddy reverse proxy
  caddy = pkgs.ekaosTest ./caddy.nix;

  # Redis default instance and named servers
  redis = pkgs.ekaosTest ./redis.nix;

  # PostgreSQL extensions, initdb args and pg_hba/pg_ident precedence
  postgresql = pkgs.ekaosTest ./postgresql.nix;

  # ekapkgs-serve binary cache behind Caddy
  ekapkgs-serve = pkgs.ekaosTest ./ekapkgs-serve.nix;

  # Hyprland session started from SDDM
  hyprland-sddm = pkgs.ekaosTest ./hyprland-sddm.nix;

  # Per-user program modules (alacritty, neovim, vscode, waybar, ...)
  home-programs = (import ./home-programs.nix { inherit pkgs; }).all;

  # services.fprintd unit installation and D-Bus activation
  fprintd = import ./fprintd.nix { inherit pkgs; };

  # Rendering of systemd.* unit options (pure eval)
  systemd-units = import ./systemd-units.nix { inherit pkgs; };
}
