{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  git,
  installShellFiles,
}:

buildGoModule (finalAttrs: {
  pname = "dstask";
  version = "1.3.0";

  nativeBuildInputs = [
    installShellFiles
  ];

  src = fetchFromGitHub {
    owner = "naggie";
    repo = "dstask";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-NPIf0yW7HYkeE2nU8nRScB9hp+Hypcbnl2DeL67MOuI=";
  };

  # Set vendorHash to "sha256-HSqAbxkkjuMulFymeqApWr/JZ+a7OUTu5EYLGPL/j2U=" because dstask vendors its dependencies (meaning
  # that third party dependencies are stored in the repository).
  #
  # Ref <https://github.com/NixOS/nixpkgs/pull/87383#issuecomment-633204382>
  # and <https://github.com/NixOS/nixpkgs/blob/d4226e3a4b5fcf988027147164e86665d382bbfa/pkgs/development/go-modules/generic/default.nix#L18>
  vendorHash = "sha256-bGqnBBOpBl3JOMzV1zh+wpqNStFP4q+dvMdfmUFi99s=";

  # The integration tests create task repositories with `git init` and dstask
  # commits every change
  nativeCheckInputs = [ git ];

  preCheck = ''
    export HOME=$(mktemp -d)
    git config --global user.name nixbld
    git config --global user.email nixbld@localhost
    git config --global init.defaultBranch master
  '';

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd dstask \
      --bash <($out/bin/dstask bash-completion) \
      --fish <($out/bin/dstask fish-completion) \
      --zsh <($out/bin/dstask zsh-completion)
  '';

  # The ldflags reduce the executable size by stripping some debug stuff.
  # The other variables are set so that the output of dstask version shows the
  # git ref and the release version from github.
  # Ref <https://github.com/NixOS/nixpkgs/pull/87383#discussion_r432097657>
  ldflags = [
    "-w"
    "-s"
    "-X github.com/naggie/dstask.VERSION=${finalAttrs.version}"
    "-X github.com/naggie/dstask.GIT_COMMIT=v${finalAttrs.version}"
  ];

  meta = {
    description = "Command line todo list with super-reliable git sync";
    homepage = finalAttrs.src.meta.homepage;
    license = lib.licenses.mit;
  };
})
