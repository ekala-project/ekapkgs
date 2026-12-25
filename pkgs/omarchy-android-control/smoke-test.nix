{
  runCommand,
  omarchy-android-control,
  python3,
}:

runCommand "omarchy-android-control-smoke-test" { } ''
  # This is Android bytecode, not a host executable. Check the installed
  # artifact the Phone client sends to app_process without contacting adb.
  ${python3}/bin/python3 - <<'PY'
  from pathlib import Path
  import struct, zlib

  dex = Path("${omarchy-android-control}/share/omarchy-android-control/omarchy-android-control.dex").read_bytes()
  assert dex.startswith(b"dex\n") and dex[7] == 0
  assert struct.unpack_from("<I", dex, 32)[0] == len(dex)
  assert struct.unpack_from("<I", dex, 8)[0] == zlib.adler32(dex[12:])
  assert b"Lorg/omarchy/phone/Server;\0" in dex
  assert b"\x04main\0" in dex
  PY
  touch "$out"
''
