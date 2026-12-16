{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  libpcap,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "softflowd";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "irino";
    repo = "softflowd";
    tag = "softflowd-v${finalAttrs.version}";
    hash = "sha256-ZkLTI82l8E3sNifb7PERyHxgwu3KsStIO6+1DT2pyIA=";
  };

  nativeBuildInputs = [
    autoreconfHook
  ];

  buildInputs = [
    libpcap
  ];

  nativeInstallCheckInputs = [
  ];

  doInstallCheck = true;

  meta = {
    description = "Flow-based network traffic analyser capable of Cisco NetFlow";
    homepage = "https://github.com/irino/softflowd";
    changelog = "https://github.com/irino/softflowd/releases/tag/spftflowd-v${finalAttrs.version}";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.unix;
  };
})
