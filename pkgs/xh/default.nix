{
  lib,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  pkg-config,
  withNativeTls ? true,
  stdenv,
  openssl,
  cacert,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "xh";
  version = "0.26.4";

  src = fetchFromGitHub {
    owner = "ducaale";
    repo = "xh";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xHoRfhNii+to2JK5Ihs+Uwyz3fXMTj9U+40p5eob/yM=";
  };

  cargoHash = "sha256-WO/1tNv1046g/b6RB5vqdLBxpxCyECth7iItsg5hWTk=";

  buildFeatures = lib.optional withNativeTls "native-tls";

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = lib.optionals (withNativeTls && !stdenv.hostPlatform.isDarwin) [ openssl ];

  # The HTTP client loads a CA bundle even for plain-HTTP tests
  nativeCheckInputs = [ cacert ];

  checkFlags = map (t: "--skip=${t}") [
    # Require network access
    "compress_request_body_online"
    "digest_auth_with_response_meta"
    "http1_0"
    "http1_1"
    "http2"
    "native_tls_works"
    "successful_digest_auth"
    "unsuccessful_digest_auth"
    "unsupported_tls_version_rustls"
    "use_ipv4"
    # Expect warnings on stderr, which xh does not print in the sandbox
    # (they do appear when running the built binary)
    "cases::compress_request_body::dont_compress_request_body_if_content_encoding_have_value"
    "cases::download::it_refuses_to_combine_continue_and_range"
    "cases::logging::checked_status_is_printed_with_single_quiet"
    "cases::logging::warning_for_invalid_redirect"
    "cases::logging::warning_for_non_utf8_redirect"
    "check_status_warning"
    "warn_for_filename_tag_on_body"
  ];

  env = {
    OPENSSL_NO_VENDOR = 1;
  };

  postInstall = ''
    installShellCompletion \
      completions/xh.{bash,fish} \
      --zsh completions/_xh

    installManPage doc/xh.1
    ln -s $out/share/man/man1/xh.1 $out/share/man/man1/xhs.1

    install -m444 -Dt $out/share/doc/xh README.md CHANGELOG.md

    ln -s $out/bin/xh $out/bin/xhs
  '';

  doInstallCheck = true;

  postInstallCheck = ''
    $out/bin/xh --help > /dev/null
    $out/bin/xhs --help > /dev/null
  '';

  meta = {
    description = "Friendly and fast tool for sending HTTP requests";
    homepage = "https://github.com/ducaale/xh";
    changelog = "https://github.com/ducaale/xh/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "xh";
  };
})
