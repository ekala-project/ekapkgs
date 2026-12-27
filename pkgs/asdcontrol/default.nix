{
  lib,
  stdenv,
  fetchFromGitHub,
  linuxHeaders,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "asdcontrol";
  version = "0.6.1";

  src = fetchFromGitHub {
    owner = "omakasui";
    repo = "asdcontrol";
    tag = "v${finalAttrs.version}";
    hash = "sha256-42hy0XK3+pgF6Pc/QwE9UT3NjN7Kv5FUIoyS1bts7r8=";
  };

  buildInputs = [ linuxHeaders ];

  makeFlags = [ "PREFIX=$(out)" ];

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  versionCheckProgramArg = "--about";

  passthru.ekapkgs-update.version-regex = "^v([0-9]+\\.[0-9]+\\.[0-9]+)$";

  meta = {
    description = "Control brightness on Apple Studio Display and Pro Display XDR monitors";
    homepage = "https://github.com/omakasui/asdcontrol";
    changelog = "https://github.com/omakasui/asdcontrol/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    mainProgram = "asdcontrol";
  };
})
