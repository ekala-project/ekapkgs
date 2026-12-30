{
  lib,
  rustPlatform,
  fetchFromGitHub,
  stdenv,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "git-graph";
  version = "0.10.0";

  src = fetchFromGitHub {
    owner = "git-bahn";
    repo = "git-graph";
    tag = "v${finalAttrs.version}";
    hash = "sha256-F94OC06u+ZAVEtTwsNU7H2qFfwPqD8IcvG4bXHFO61A=";
  };

  cargoHash = "sha256-qoXqV/Q/jPNo1q8u6flC9kuzOR9G+sqQ1BeKvFCx5/Y=";

  meta = {
    description = "Command line tool to show clear git graphs arranged for your branching model";
    homepage = "https://github.com/git-bahn/git-graph";
    license = lib.licenses.mit;
    mainProgram = "git-graph";
  };
})
