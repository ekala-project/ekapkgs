{
  fetchFromGitHub,
  lib,
  lz4,
  lzop,
  rustPlatform,
  stdenv,
  zstd,
}:

rustPlatform.buildRustPackage rec {
  pname = "3cpio";
  version = "0.14.1";

  src = fetchFromGitHub {
    owner = "bdrung";
    repo = "3cpio";
    tag = version;
    hash = "sha256-s54LW5ZqmPFXw6obI2GrmtjQzAiPd/QFS1pu4Z3o6uI=";
  };

  cargoHash = "sha256-ZkIwW+YrsOOqqBhhJPcIyxSQQMzZiWXTMa2Spfi6IuU=";

  nativeCheckInputs = [
    lz4
    lzop
    zstd
  ];

  checkFlags = [
    # Some skipped names are prefixes of tests that do work.
    "--exact"
  ]
  ++ map (t: "--skip=${t}") [
    # The Nix sandbox forbids setting the setuid/setgid bits.
    "extract::tests::test_write_directory_with_setuid"
    "extract::tests::test_write_file_with_setuid"
  ]
  ++ map (t: "--skip=manifest::tests::${t}") [
    # These tests stat host FHS paths (/usr/bin/gzip, /usr, /bin, /etc, /run,
    # /dev/console) that do not exist (or differ) in the Nix sandbox.
    "test_file_from_line_empty_fields"
    "test_file_from_line_fields_with_dash"
    "test_file_from_line_full_regular_file"
    "test_file_from_line_location_character_device"
    "test_file_from_line_location_directory"
    "test_file_from_line_location_duplicate_file"
    "test_file_from_line_location_regular_file"
    "test_file_from_line_location_symlink"
    "test_manifest_from_input"
  ]
  ++ map (t: "--skip=${t}") [
    # These CLI tests archive the host's /usr directory.
    "test_create_compressed_cpio_on_stdout"
    "test_create_cpio_file"
    "test_create_cpio_on_stdout"
    "test_create_data_align"
    "test_create_uncompressed_plus_zstd_on_stdout"
    # Expects gzip in the default PATH (/usr/bin, /bin) when PATH is unset.
    "test_list_content_compressed_cpio_path_unset"
  ];

  meta = {
    description = "Manage initrd cpio archives";
    homepage = "https://github.com/bdrung/3cpio";
    license = lib.licenses.isc;
    mainProgram = "3cpio";
    # broken due to signature mismatch in libc crate on darwin:
    # https://github.com/rust-lang/libc/issues/4360
    broken = stdenv.hostPlatform.isDarwin;
    platforms = lib.platforms.unix;
  };
}
