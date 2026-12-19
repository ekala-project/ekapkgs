{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:
buildNpmPackage rec {
  pname = "eslint";
  version = "10.16.0";

  src = fetchFromGitHub {
    owner = "eslint";
    repo = "eslint";
    tag = "v${version}";
    hash = "sha256-sv4IO3Nm2TpBbs7eRhnmdS28BEkcmExH9O8utXqqj30=";
  };

  # NOTE: Generating lock-file
  # npm install --package-lock-only
  postPatch = ''
    cp ${./package-lock.json} package-lock.json
  '';

  npmDepsHash = "sha256-ZXlKVXaW0OjbM47yCUStWnkI5/KRsX8csy6j0aptYtg=";

  npmInstallFlags = [ "--omit=dev" ];

  npmFlags = [ "--ignore-scripts" ];

  dontNpmBuild = true;

  dontNpmPrune = true;

  # Delete dangling symlinks
  preFixup = ''
    rm $out/lib/node_modules/eslint/node_modules/{eslint-config-eslint,@eslint/js}
  '';

  meta = {
    changelog = "https://github.com/eslint/eslint/blob/${src.rev}/CHANGELOG.md";
    description = "Find and fix problems in your JavaScript code";
    homepage = "https://eslint.org";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
}
