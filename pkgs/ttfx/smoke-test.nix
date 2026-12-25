{ runCommand, ttfx }:

runCommand "ttfx-smoke-test" { } ''
  echo "Cinque" > banner
  render() {
    timeout 10 ${ttfx}/bin/ttfx --no-color --frame-rate 0 --seed 44 "$@" print
  }
  render -i banner > from-file
  render < banner > from-stdin
  cmp from-file from-stdin
  tail -c 32 from-file | grep -F "Cinque"
  test -s ${ttfx}/share/licenses/ttfx/NOTICE
  touch "$out"
''
