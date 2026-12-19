{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  replaceVars,
  scdoc,
}:

buildGoModule (finalAttrs: {
  pname = "shfmt";
  version = "3.15.0";

  src = fetchFromGitHub {
    owner = "mvdan";
    repo = "sh";
    tag = "v${finalAttrs.version}";
    hash = "sha256-MQthzEJmsdzv3zfUR5CqG800uwvw0Ihvpnoeoq1eJw4=";
  };

  vendorHash = "sha256-ST6qziylJMlZml+Hv6sJSOZIqtYXEHKJcKih/SDJvB4=";

  patches = [
    (replaceVars ./version.patch {
      inherit (finalAttrs) version;
    })
  ];

  subPackages = [ "cmd/shfmt" ];

  ldflags = [
    "-s"
    "-w"
  ];

  nativeBuildInputs = [
    installShellFiles
    scdoc
  ];

  postBuild = ''
    scdoc < cmd/shfmt/shfmt.1.scd > shfmt.1
    installManPage shfmt.1
  '';

  versionCheckProgramArg = "--version";

  meta = {
    homepage = "https://github.com/mvdan/sh";
    changelog = "https://github.com/mvdan/sh/releases/tag/v${finalAttrs.version}";
    description = "Shell parser and formatter";
    longDescription = ''
      shfmt formats shell programs. It can use tabs or any number of spaces to indent.
      You can feed it standard input, any number of files or any number of directories to recurse into.
    '';
    license = lib.licenses.bsd3;
    mainProgram = "shfmt";
    platforms = lib.platforms.unix;
  };
})
