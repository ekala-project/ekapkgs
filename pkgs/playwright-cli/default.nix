{
  lib,
  stdenvNoCC,
  fetchurl,
  nodejs,
  makeWrapper,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

let
  # The CLI requires these exact builds, including the date suffix.
  browserVersion = "1.67.0-alpha-2026-12-17";
  playwright = fetchurl {
    url = "https://registry.npmjs.org/playwright/-/playwright-${browserVersion}.tgz";
    hash = "sha256-Y/TQursLdmn7U/9RVdqxVX+MozvuF7sEeNR3HQv9iTE=";
  };
  core = fetchurl {
    url = "https://registry.npmjs.org/playwright-core/-/playwright-core-${browserVersion}.tgz";
    hash = "sha256-TNDLokJ18Nf72nHkQWQgBej38PyTfwnte/PVPF7YmfE=";
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "playwright-cli";
  version = "0.1.27";

  src = fetchurl {
    url = "https://registry.npmjs.org/@playwright/cli/-/cli-${finalAttrs.version}.tgz";
    hash = "sha256-iOHOI/TTa7LwEG+UoGPF6cUSxO1bSYRi8GjsA794idU=";
  };

  nativeBuildInputs = [
    makeWrapper
    nodejs
  ];
  buildInputs = [ nodejs ];
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    dest="$out/lib/node_modules"
    mkdir -p "$dest/@playwright/cli" "$dest/playwright" "$dest/playwright-core"
    cp -r . "$dest/@playwright/cli/"
    tar -xf ${playwright} --strip-components=1 -C "$dest/playwright"
    tar -xf ${core} --strip-components=1 -C "$dest/playwright-core"
    node -e '
      const deps = require("./package.json").dependencies;
      for (const name of ["playwright", "playwright-core"]) {
        if (deps[name] !== "${browserVersion}") throw Error("Update the pinned " + name + " dependency");
      }
    '

    # Let the default Chrome channel use an installed system browser.
    # Other channels and explicit executable paths remain user-selectable.
    substituteInPlace "$dest/playwright-core/lib/coreBundle.js" \
      --replace-fail '"/opt/google/chrome/chrome"' \
        '(["/run/current-system/sw/bin/google-chrome-stable", "/run/current-system/sw/bin/chromium"].find(p => require("fs").existsSync(p)) || "/opt/google/chrome/chrome")'

    makeWrapper ${lib.getExe nodejs} "$out/bin/playwright-cli" \
      --add-flags "$dest/@playwright/cli/playwright-cli.js"

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  versionCheckProgramArg = "--version";

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "Command-line browser automation with Playwright";
    homepage = "https://github.com/microsoft/playwright-cli";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
    mainProgram = "playwright-cli";
  };
})
