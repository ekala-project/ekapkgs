{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "stylua";
  version = "2.7.0";

  src = fetchFromGitHub {
    owner = "johnnymorganz";
    repo = "stylua";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-3rmNzAcA0OMAZcG3LfGuzucf8pv5FpXLX+dKGDPbv4Q=";
  };

  cargoHash = "sha256-Z9jAagJbPxJwKcRX6JV6gDh9QwYbt35SK7YxjKZqzpc=";

  postPatch = ''
    rm .cargo/config.toml
  '';

  buildFeatures = [
    "lua54"
    "luajit"
    "luau"
  ];

  meta = {
    description = "Opinionated Lua code formatter";
    homepage = "https://github.com/johnnymorganz/stylua";
    changelog = "https://github.com/johnnymorganz/stylua/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mpl20;
    mainProgram = "stylua";
  };
})
