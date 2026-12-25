{
  runCommand,
  omarchy-speedtest,
  python3,
}:

runCommand "omarchy-speedtest-smoke-test" { } ''
  cmp ${omarchy-speedtest}/bin/omarchy-speedtest ${omarchy-speedtest}/lib/omarchy/speedtest

  # Keep the CLI test on loopback. Throttle the response so the five-second
  # measurement closes mid-transfer, as it does on a slow connection.
  ${python3}/bin/python3 - <<'PY'
  from http.server import BaseHTTPRequestHandler, HTTPServer
  import json, os, subprocess, threading, time

  # The binary deliberately exits when its parent is PID 1 (the sandbox shell).
  program = "${omarchy-speedtest}/bin/omarchy-speedtest"
  assert subprocess.check_output([program, "--version"], text=True).strip() == "omarchy-speedtest ${omarchy-speedtest.version}"

  class Handler(BaseHTTPRequestHandler):
      protocol_version = "HTTP/1.1"

      def do_GET(self):
          if self.path == "/latency":
              self.send_response(204)
              self.end_headers()
              return
          assert self.path.startswith("/down?bytes=")
          size = int(self.path.split("=")[1])
          self.send_response(200)
          self.send_header("Content-Length", str(size))
          self.end_headers()
          for _ in range(size // 65536):
              self.wfile.write(bytes(65536))
              time.sleep(0.05)

  with HTTPServer(("127.0.0.1", 0), Handler) as server:
      threading.Thread(target=server.serve_forever, daemon=True).start()
      env = dict(os.environ, OMARCHY_SPEEDTEST_CONNECTIONS="1",
                 OMARCHY_SPEEDTEST_URL=f"http://127.0.0.1:{server.server_port}")
      result = json.loads(subprocess.check_output(
          [program, "down", "--json"], env=env, timeout=20))
      assert result["connections"] == 1 and result["bytes"] > 0 and result["mbps"] > 0, result
  PY
  touch "$out"
''
