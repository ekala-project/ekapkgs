{
  lib,
  stdenv,
  callPackage,
  cups,
  fetchurl,
  srcOnly,
  stdenvNoCC,
  commandLineArgs ? "",
  useVSCodeRipgrep ? false,
}:

let
  buildVscode = callPackage ../../build-support/vscode/generic.nix { };

  inherit (stdenv.hostPlatform) system;
  throwSystem = throw "Unsupported system: ${system}";

  plat =
    {
      x86_64-linux = "linux-x64";
      aarch64-linux = "linux-arm64";
    }
    .${system} or throwSystem;

  archive_fmt = "tar.gz";

  hashes = {
    x86_64-linux = "sha256-wd64d5SO0vxiRe0CKHHpZcdRETh8p6N5AGAI1ThuglU=";
    aarch64-linux = "sha256-KbOhP7HnMGAjMMlkBql6OvtX+VyexdIOn7WazUtjlAQ=";
  };

  hash = hashes.${system} or throwSystem;

  # Please backport all compatible updates to the stable release.
  # This is important for the extension ecosystem.
  version = "1.151.1";

  # The update server (update.code.visualstudio.com) expects the version path
  # segment in X.Y.Z form, so we normalize X.Y to X.Y.0 (e.g. "1.110" -> "1.110.0").
  downloadVersion = lib.versions.pad 3 version;

  # This is used for VS Code - Remote SSH test
  rev = "5333c1dd678257d8b3d71cbd683e0923ad2d3d0d";
in
(buildVscode {
  pname = "vscode";
  inherit
    version
    rev
    commandLineArgs
    useVSCodeRipgrep
    ;

  executableName = "code";

  longName = "Visual Studio Code";

  shortName = "Code";

  src = fetchurl {
    name = "VSCode_${downloadVersion}_${plat}.${archive_fmt}";
    url = "https://update.code.visualstudio.com/${downloadVersion}/${plat}/stable";
    inherit hash;
  };

  sourceRoot = "";

  # As tests run without networking, we need to download this for the Remote SSH server
  vscodeServer = srcOnly {
    name = "vscode-server-${rev}.tar.gz";
    src = fetchurl {
      name = "vscode-server-${rev}.tar.gz";
      url = "https://update.code.visualstudio.com/commit:${rev}/server-linux-x64/stable";
      hash = "sha256-YxGDVNuM7xRUlSNitfaN+q6xLInWZ4sNU9cDiEx1Wpg=";
    };
    stdenv = stdenvNoCC;
  };

  hasVsceSign = true;

  # Expose the builder so that other VS Code forks can reuse it
  passthru = { inherit buildVscode; };

  meta = {
    description = "Code editor developed by Microsoft";
    mainProgram = "code";
    longDescription = ''
      Code editor developed by Microsoft. It includes support for debugging,
      embedded Git control, syntax highlighting, intelligent code completion,
      snippets, and code refactoring. It is also customizable, so users can
      change the editor's theme, keyboard shortcuts, and preferences
    '';
    homepage = "https://code.visualstudio.com/";
    downloadPage = "https://code.visualstudio.com/Updates";
    changelog = "https://code.visualstudio.com/updates/v${
      lib.replaceString "." "_" (lib.versions.majorMinor version)
    }";
    license = lib.licenses.unfree;
    platforms = builtins.attrNames hashes;
  };
}).overrideAttrs
  (old: {
    buildInputs = (old.buildInputs or [ ]) ++ [ cups ];
    passthru = (old.passthru or { }) // {
      ekapkgs-update.update-script = toString ./list-versions.sh;
    };
  })
