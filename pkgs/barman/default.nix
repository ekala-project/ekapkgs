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
  version = "3.21.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "EnterpriseDB";
    repo = "barman";
    tag = "release/${finalAttrs.version}";
    hash = "sha256-8KF2O8v0S7cbdvgpQJ4McGJmM/DM8exZDtlnwo4e3uU=";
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
    # Expect sys.argv[0] to be an executable, but pytestCheckHook runs
    # python -m pytest, so it is pytest's __main__.py
    "TestBarmanSubProcess and test_init_args"
    "TestBarmanSubProcess and test_init_minimal_cmd"
    "TestBarmanSubProcess and test_simple_invocation"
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
