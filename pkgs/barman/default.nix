{
  lib,
  stdenv,
  fetchFromGitHub,
  file,
  python3Packages,
  rsync,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "barman";
  version = "3.21.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "EnterpriseDB";
    repo = "barman";
    tag = "release/${finalAttrs.version}";
    hash = "sha256-Qr1z+yqgXeDUs0f5ThROnhwYx/ngOVryGHIym0CWNNc=";
  };

  patches = [
    ./unwrap-subprocess.patch
  ];

  postPatch = ''
    substituteInPlace src/barman/encryption.py \
      --replace-fail '"file"' '"${lib.getExe file}"'
  '';

  build-system = with python3Packages; [
    uv-build
  ];

  dependencies = with python3Packages; [
    argcomplete
    azure-identity
    azure-mgmt-compute
    azure-storage-blob
    boto3
    google-cloud-compute
    google-cloud-storage
    grpcio
    psycopg2
    python-dateutil
    python-snappy
  ];

  nativeCheckInputs = [
    python3Packages.lz4
    python3Packages.mock
    python3Packages.pytestCheckHook
    python3Packages.zstandard
    rsync
  ];

  disabledTests = [
    "test_help_output"
    "test_exits_on_unsupported_target"
    "test_resolve_mounted_volume_failure"
  ];

  meta = {
    description = "Backup and Recovery Manager for PostgreSQL";
    homepage = "https://www.pgbarman.org/";
    changelog = "https://github.com/EnterpriseDB/barman/blob/${finalAttrs.src.tag}/RELNOTES.md";
    mainProgram = "barman";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.unix;
  };
})
