{
  lib,
  stdenv,
  callPackage,
  fetchurl,
  appimageTools,
  bash,
  cups,
  runCommand,
  desktop-file-utils,
  jq,
  commandLineArgs ? "",
  useVSCodeRipgrep ? true,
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

  pname = "cursor";
  version = "3.36.4";
  vscodeVersion = "1.151.0";
  downloadRev = "5bc9968f8fd296fb222e9752a5194c9ae05aa76c";

  sources = {
    x86_64-linux = fetchurl {
      url = "https://downloads.cursor.com/production/${downloadRev}/linux/x64/Cursor-${version}-x86_64.AppImage";
      hash = "sha256-zdMbKsaQMf1i9I07PgtzmyN8Ya2bbEgo8qkTakJa2dg=";
    };
    aarch64-linux = fetchurl {
      url = "https://downloads.cursor.com/production/${downloadRev}/linux/arm64/Cursor-${version}-aarch64.AppImage";
      hash = "sha256-PqF1SstGjJ3r+ZtyFYsS2IFzJqwKC34u32mEujn+rkI=";
    };
  };

  source = sources.${system} or throwSystem;
  ripgrepPath = "@cursor/ripgrep-${plat}/bin/rg";
in
(buildVscode {
  inherit
    pname
    version
    vscodeVersion
    commandLineArgs
    useVSCodeRipgrep
    ripgrepPath
    ;

  executableName = "cursor";

  longName = "Cursor";

  shortName = "Cursor";

  libraryName = "cursor";

  iconName = "cursor";

  src = appimageTools.extract {
    inherit pname version;
    src = source;
  };

  sourceRoot = "${pname}-${version}-extracted/usr/share/cursor";

  # Cursor ships a launcher script that resolves its own VSCODE_PATH.
  patchVSCodePath = false;

  meta = {
    description = "AI-powered code editor built on VS Code";
    homepage = "https://cursor.com";
    changelog = "https://cursor.com/changelog";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "cursor";
  };
}).overrideAttrs
  (
    finalAttrs: oldAttrs: {
      buildInputs = (oldAttrs.buildInputs or [ ]) ++ [
        bash
        cups
      ];

      autoPatchelfIgnoreMissingDeps =
        (oldAttrs.autoPatchelfIgnoreMissingDeps or [ ])
        ++ lib.optionals (!stdenv.hostPlatform.isMusl) [
          "libc.musl-*.so.*" # musl-based node modules are not used on glibc systems
        ];

      postInstall = (oldAttrs.postInstall or "") + ''
        install -Dm644 ../mime/packages/cursor-workspace.xml -t "$out/share/mime/packages"
        rm -f "$out/lib/cursor/resources/appimageupdatetool.AppImage"
        patchShebangs --host "$out/lib/cursor/bin"
      '';

      preFixup = (oldAttrs.preFixup or "") + ''
        substituteInPlace "$out/share/applications/cursor.desktop" \
          --replace-fail "MimeType=" "MimeType=application/x-cursor-workspace;"
      '';

      passthru = (oldAttrs.passthru or { }) // {
        tests.smoke =
          runCommand "code-cursor-smoke"
            {
              nativeBuildInputs = [
                desktop-file-utils
                jq
              ];
            }
            ''
              export HOME="$TMPDIR"
              pkg=${finalAttrs.finalPackage}
              desktop-file-validate "$pkg/share/applications/cursor.desktop"
              desktop-file-validate "$pkg/share/applications/cursor-url-handler.desktop"
              grep -q 'application/x-cursor-workspace;' "$pkg/share/applications/cursor.desktop"
              test -s "$pkg/share/pixmaps/cursor.png"
              test -s "$pkg/share/icons/hicolor/1024x1024/apps/cursor.png"
              test -s "$pkg/share/mime/packages/cursor-workspace.xml"
              test ! -e "$pkg/lib/cursor/resources/appimageupdatetool.AppImage"
              jq -e 'has("updateUrl") | not' "$pkg/lib/cursor/resources/app/product.json" >/dev/null
              jq -e 'has("backupUpdateUrl") | not' "$pkg/lib/cursor/resources/app/product.json" >/dev/null
              "$pkg/lib/cursor/resources/app/node_modules/${ripgrepPath}" --version | grep -q 'ripgrep'
              "$pkg/bin/cursor" --version > version.txt
              head -n 1 version.txt | grep -Fx "${finalAttrs.version}"
              touch "$out"
            '';
      };
    }
  )
