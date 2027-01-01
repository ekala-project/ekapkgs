# Syncthing test
#
# A fixed cert/key pins the device ID, declared devices, folders and options
# are applied by syncthing-init through the REST API, and devices added
# outside the config are removed again (overrideDevices).

{ pkgs, ... }:

let
  ekapkgsModules = import ../modules/module-list.nix;

  # Throwaway identity for the test; any self-signed cert works
  keys = pkgs.runCommand "syncthing-test-keys" { nativeBuildInputs = [ pkgs.openssl ]; } ''
    mkdir $out
    openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:secp384r1 -nodes \
      -keyout $out/key.pem -out $out/cert.pem -subj /CN=syncthing -days 36500
  '';

  # Valid device ID (from syncthing's own protocol tests)
  peerID = "P56IOI7-MZJNU2Y-IQGDREY-DM2MGTI-MGL3BXN-PQ6W5BM-TBBZ4TJ-XZWICQ2";
in

{
  name = "syncthing";

  meta = {
    description = "Test the Syncthing module";
    timeout = 600;
  };

  nodes = {
    machine =
      { pkgs, ... }:
      {
        imports = ekapkgsModules;

        boot.kernelPackages = pkgs.linux.pkgs;
        boot.loader.systemd-boot.enable = true;
        virtualisation.enable = true;

        environment.systemPackages = [
          pkgs.curl
          pkgs.jq
          pkgs.openssl
        ];

        services.syncthing = {
          enable = true;
          cert = "${keys}/cert.pem";
          key = "${keys}/key.pem";
          settings = {
            options.relaysEnabled = false;
            gui.theme = "black";
            devices.peer.id = peerID;
            folders.docs = {
              path = "/var/lib/syncthing/docs";
              devices = [ "peer" ];
            };
          };
        };
      };
  };

  testScript = ''
    import base64, hashlib

    def luhn(s):
        alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"
        factor, total = 1, 0
        for c in s:
            a = factor * alphabet.index(c)
            factor = 2 if factor == 1 else 1
            total += a // 32 + a % 32
        return alphabet[(32 - total % 32) % 32]

    def device_id(der_sha256_hex):
        b32 = base64.b32encode(bytes.fromhex(der_sha256_hex)).decode().rstrip("=")
        chunks = [b32[i:i + 13] for i in range(0, 52, 13)]
        s = "".join(c + luhn(c) for c in chunks)
        return "-".join(s[i:i + 7] for i in range(0, 56, 7))

    api = (
        "curl -sf -H \"X-API-Key: $(sed -n 's:.*<apikey>\\(.*\\)</apikey>.*:\\1:p' "
        "/var/lib/syncthing/.config/syncthing/config.xml)\" http://127.0.0.1:8384/rest"
    )

    machine.start()
    machine.wait_for_unit("syncthing.service")
    machine.wait_for_unit("syncthing-init.service")
    # syncthing-init may have triggered a restart (restart-required options)
    machine.wait_until_succeeds(f"{api}/system/status")

    # cert/key installed privately; the device ID follows from the cert
    machine.succeed("test \"$(stat -c '%a %U' /var/lib/syncthing/.config/syncthing/key.pem)\" = '400 syncthing'")
    machine.succeed("cmp ${keys}/cert.pem /var/lib/syncthing/.config/syncthing/cert.pem")
    der = machine.succeed("openssl x509 -in ${keys}/cert.pem -outform DER | sha256sum | cut -d' ' -f1").strip()
    my_id = machine.succeed(f"{api}/system/status | jq -r .myID").strip()
    assert my_id == device_id(der), f"{my_id} != {device_id(der)}"

    # Declarative settings applied
    machine.succeed(f"{api}/config/devices | jq -e '.[] | select(.deviceID == \"${peerID}\" and .name == \"peer\")'")
    machine.succeed(f"{api}/config/folders | jq -e '.[] | select(.id == \"docs\" and .path == \"/var/lib/syncthing/docs\") | .devices[] | select(.deviceID == \"${peerID}\")'")
    machine.succeed(f"{api}/config/options | jq -e '.relaysEnabled == false'")
    machine.succeed(f"{api}/config/gui | jq -e '.theme == \"black\"'")

    # A device added outside the config is removed on the next init run,
    # while the local device is kept
    other = machine.succeed("syncthing generate --home=/tmp/other 2>&1 | grep -o '[A-Z2-7]\\{7\\}\\(-[A-Z2-7]\\{7\\}\\)\\{7\\}' | head -1").strip()
    machine.succeed(f"{api}/config/devices -X POST -d '{{\"deviceID\": \"{other}\"}}'")
    machine.succeed(f"{api}/config/devices | jq -e '.[] | select(.deviceID == \"{other}\")'")
    machine.succeed("systemctl restart syncthing-init.service")
    machine.wait_until_succeeds(f"{api}/system/status")
    machine.fail(f"{api}/config/devices | jq -e '.[] | select(.deviceID == \"{other}\")'")
    machine.succeed(f"{api}/config/devices | jq -e '.[] | select(.deviceID == \"{my_id}\")'")

    machine.shutdown()
  '';
}
