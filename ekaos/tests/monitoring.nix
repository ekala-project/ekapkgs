# Monitoring stack test
#
# Boots Prometheus, the node exporter and Grafana, then checks that
# Prometheus scrapes the exporter and that Grafana comes up with its
# provisioned Prometheus datasource.

{ pkgs, ... }:

let
  ekapkgsModules = import ../modules/module-list.nix;
in

{
  name = "monitoring";

  meta = {
    description = "Test Prometheus, the node exporter and Grafana";
    timeout = 600;
  };

  nodes = {
    machine =
      { pkgs, ... }:
      {
        imports = ekapkgsModules;

        boot.kernelPackages = pkgs.linuxPackages;
        boot.loader.systemd-boot.enable = true;
        virtualisation.enable = true;

        environment.systemPackages = [
          pkgs.curl
          pkgs.jq
        ];

        services.prometheus = {
          enable = true;
          globalConfig.scrape_interval = "2s";
          scrapeConfigs = [
            {
              job_name = "node";
              static_configs = [ { targets = [ "127.0.0.1:9100" ]; } ];
            }
          ];
          rules = [
            ''
              groups:
                - name: test
                  rules:
                    - alert: NodeDown
                      expr: up{job="node"} == 0
            ''
          ];
        };

        services.prometheus.exporters.node = {
          enable = true;
          listenAddress = "127.0.0.1";
        };

        services.grafana = {
          enable = true;
          settings.security.admin_password = "$__file{/etc/grafana-admin-password}";
          provision = {
            enable = true;
            datasources.settings.datasources = [
              {
                name = "Prometheus";
                uid = "prometheus";
                type = "prometheus";
                url = "http://127.0.0.1:9090";
                isDefault = true;
              }
            ];
          };
        };

        environment.etc."grafana-admin-password".text = "hunter2";
      };
  };

  testScript = ''
    machine.start()
    machine.wait_for_unit("multi-user.target")

    machine.wait_for_unit("prometheus-node-exporter.service")
    machine.wait_for_open_port(9100)
    machine.succeed("curl -sf http://127.0.0.1:9100/metrics | grep -q '^node_cpu_seconds_total'")

    machine.wait_for_unit("prometheus.service")
    machine.wait_for_open_port(9090)
    machine.wait_until_succeeds(
        "curl -sf http://127.0.0.1:9090/api/v1/targets"
        " | jq -e '.data.activeTargets[] | select(.labels.job == \"node\") | .health == \"up\"'",
        timeout=60,
    )
    machine.succeed(
        "curl -sf http://127.0.0.1:9090/api/v1/rules"
        " | jq -e '.data.groups[] | select(.name == \"test\")'"
    )

    machine.wait_for_unit("grafana.service")
    machine.wait_for_open_port(3000)
    machine.wait_until_succeeds(
        "curl -sf http://127.0.0.1:3000/api/health | jq -e '.database == \"ok\"'",
        timeout=120,
    )
    machine.succeed(
        "curl -sf -u admin:hunter2 http://127.0.0.1:3000/api/datasources/uid/prometheus"
        " | jq -e '.type == \"prometheus\" and .url == \"http://127.0.0.1:9090\"'"
    )

    machine.shutdown()
  '';
}
