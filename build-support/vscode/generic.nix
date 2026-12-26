{
  stdenv,
  lib,
  coreutils,
  gawk,
  getconf,
  grep,
  sed,
  jq,
  copyDesktopItems,
  makeDesktopItem,
  unzip,
  libsecret,
  buildPackages,
  at-spi2-core,
  autoPatchelfHook,
  buildFHSEnv,
  alsa-lib,
  libgbm,
  nss,
  nspr,
  libxrandr,
  libxfixes,
  libxext,
  libxdamage,
  libxcomposite,
  libx11,
  libxkbfile,
  libxcb,
  systemdLibs,
  fontconfig,
  imagemagick,
  libdbusmenu,
  glib,
  wayland,
  libglvnd,
  openssl,
  webkitgtk_4_1,
  ripgrep,
  which,
  libxtst,
  libjpeg8,
  pipewire,
  libei,

  # needed to fix "Save as Root"
  asar,
  bash,
}:

# Extends stdenv.mkDerivation: any extra mkDerivation attribute is passed
# through. List attributes (buildInputs, nativeBuildInputs, ...) are appended
# to the defaults below, hook scripts (postPatch, preFixup, postFixup) are
# appended after the default snippets and passthru is merged.
lib.extendMkDerivation {
  constructDrv = stdenv.mkDerivation;

  excludeDrvArgNames = [
    "vscodeVersion"
    "commandLineArgs"
    "executableName"
    "longName"
    "shortName"
    "libraryName"
    "iconName"
    "rev"
    "vscodeServer"
    "sourceExecutableName"
    "useVSCodeRipgrep"
    "ripgrepPath"
    "hasVsceSign"
    "patchVSCodePath"
    "customizeFHSEnv"
  ];

  extendDrvArgs =
    finalAttrs:
    {
      # Attributes inherit from specific versions
      version,
      vscodeVersion ? version,
      src,
      meta,
      sourceRoot,
      commandLineArgs,
      executableName,
      longName,
      shortName,
      pname,
      libraryName ? "vscode",
      iconName ? "vs${executableName}",
      dontFixup ? false,
      rev ? null,
      vscodeServer ? null,
      sourceExecutableName ? executableName,
      useVSCodeRipgrep ? false,
      ripgrepPath ? null,
      hasVsceSign ? false,
      patchVSCodePath ? true,

      # Customize FHS environment
      # Function that takes default buildFHSEnv arguments and returns modified arguments
      customizeFHSEnv ? args: args,

      # mkDerivation attributes which are extended rather than replaced
      buildInputs ? [ ],
      nativeBuildInputs ? [ ],
      runtimeDependencies ? [ ],
      autoPatchelfIgnoreMissingDeps ? [ ],
      appendRunpaths ? [ ],
      desktopItems ? [ ],
      passthru ? { },
      postPatch ? "",
      preFixup ? "",
      postFixup ? "",
      ...
    }:

    let

      # Vscode and variants allow for users to download and use extensions
      # which often include the usage of pre-built binaries.
      # This has been an on-going painpoint for many users, as
      # a full extension update cycle has to be done through nixpkgs
      # in order to create or update extensions.
      # See: #83288 #91179 #73810 #41189
      #
      # buildFHSEnv allows for users to use the existing vscode
      # extension tooling without significant pain.
      fhs =
        {
          additionalPkgs ? pkgs: [ ],
        }:
        let
          defaultArgs = {
            # also determines the name of the wrapped command
            pname = executableName;
            inherit version;

            # additional libraries which are commonly needed for extensions
            targetPkgs =
              pkgs:
              (with pkgs; [
                # ld-linux-x86-64-linux.so.2 and others
                glibc

                # dotnet
                curl
                icu
                libunwind
                libuuid
                lttng-ust
                openssl
                zlib

                # mono
                krb5

                # Needed for headless browser-in-vscode based plugins such as
                # anything based on Puppeteer https://pptr.dev .
                # e.g. Roo Code
                glib
                nspr
                nss
                dbus
                at-spi2-core
                cups
                expat
                libxkbcommon
                libx11
                libxcomposite
                libxdamage
                libxcb
                libxext
                libxfixes
                libxrandr
                cairo
                pango
                alsa-lib
                libgbm
                udev
                libudev0-shim
              ])
              ++ additionalPkgs pkgs;

            extraBwrapArgs = [
              "--bind-try /etc/nixos/ /etc/nixos/"
              "--ro-bind-try /etc/xdg/ /etc/xdg/"
              "--ro-bind-try /etc/vscode/policy.json /etc/vscode/policy.json"
            ];

            # symlink shared assets, including icons and desktop entries
            extraInstallCommands = ''
              ln -s "${finalAttrs.finalPackage}/share" "$out/"
            '';

            runScript = "${finalAttrs.finalPackage}/bin/${executableName}";

            # vscode likes to kill the parent so that the
            # gui application isn't attached to the terminal session
            dieWithParent = false;

            passthru = {
              inherit executableName;
              inherit (finalAttrs.finalPackage) pname version; # for home-manager module
            };

            meta = meta // {
              description = "Wrapped variant of ${pname} which launches in a FHS compatible environment, should allow for easy usage of extensions without nix-specific modifications";
            };
          };
          customizedArgs = customizeFHSEnv defaultArgs;
        in
        buildFHSEnv customizedArgs;
    in
    {
      inherit
        pname
        version
        src
        sourceRoot
        dontFixup
        ;

      passthru = {
        inherit
          executableName
          iconName
          longName
          vscodeVersion
          ;
        fhs = (fhs { }).overrideAttrs (old: {
          strictDeps = true;
          __structuredAttrs = true;
        });
        fhsWithPackages =
          f:
          (fhs { additionalPkgs = f; }).overrideAttrs (old: {
            strictDeps = true;
            __structuredAttrs = true;
          });
      }
      // lib.optionalAttrs (vscodeServer != null) {
        inherit rev vscodeServer;
      }
      // passthru;

      desktopItems = [
        (makeDesktopItem {
          name = executableName;
          desktopName = longName;
          comment = "Code Editing. Redefined.";
          genericName = "Text Editor";
          exec = "${executableName} %F";
          icon = iconName;
          startupNotify = true;
          startupWMClass = shortName;
          categories = [
            "Utility"
            "TextEditor"
            "Development"
            "IDE"
          ];
          mimeTypes = [
            "application/x-code-workspace"
            "text/plain"
            "inode/directory"
          ];
          keywords = [ "vscode" ];
          actions.new-empty-window = {
            name = "New Empty Window";
            exec = "${executableName} --new-window %F";
            icon = iconName;
          };
        })
        (makeDesktopItem {
          name = executableName + "-url-handler";
          desktopName = longName + " - URL Handler";
          comment = "Code Editing. Redefined.";
          genericName = "Text Editor";
          exec = executableName + " --open-url %U";
          icon = iconName;
          startupNotify = true;
          categories = [
            "Utility"
            "TextEditor"
            "Development"
            "IDE"
          ];
          mimeTypes = [ "x-scheme-handler/${iconName}" ];
          keywords = [ "vscode" ];
          noDisplay = true;
        })
      ]
      ++ desktopItems;

      strictDeps = true;
      __structuredAttrs = true;

      buildInputs = [
        libsecret
        alsa-lib
        at-spi2-core
        libgbm
        nss
        nspr
        systemdLibs
        webkitgtk_4_1
        libxkbfile
        libxtst
        libjpeg8.out
        pipewire
        libei
      ]
      ++ buildInputs;

      runtimeDependencies = [
        systemdLibs
        fontconfig.lib
        libdbusmenu
        wayland
        libsecret
      ]
      ++ runtimeDependencies;

      nativeBuildInputs = [
        unzip
        imagemagick
        autoPatchelfHook
        asar
        copyDesktopItems
        jq
        # override doesn't preserve splicing https://github.com/NixOS/nixpkgs/issues/132651
        # Has to use `makeShellWrapper` from `buildPackages` even though `makeShellWrapper` from the inputs is spliced because `propagatedBuildInputs` would pick the wrong one because of a different offset.
        (buildPackages.wrapGAppsHook3.override { makeWrapper = buildPackages.makeShellWrapper; })
      ]
      ++ nativeBuildInputs;

      # autoPatchelfHook cannot index libwebkit2gtk-4.1.so because pyelftools
      # fails to parse it (ELFError: String Table not found).  Ignore the
      # missing dep and add the library path via appendRunpaths so it is still
      # available at runtime for libmsalruntime.so (Microsoft Authentication).
      autoPatchelfIgnoreMissingDeps = [
        "libwebkit2gtk-4.1.so.0"
      ]
      ++ autoPatchelfIgnoreMissingDeps;
      appendRunpaths = [
        "${webkitgtk_4_1}/lib"
      ]
      ++ appendRunpaths;

      dontBuild = true;
      dontConfigure = true;
      noDumpEnvVars = true;

      installPhase = ''
        runHook preInstall

        mkdir -p "$out/lib/${libraryName}" "$out/bin"
        cp -r ./* "$out/lib/${libraryName}"

        ln -s "$out/lib/${libraryName}/bin/${sourceExecutableName}" "$out/bin/${executableName}"

        mkdir -p "$out/share/pixmaps"
        icon_file="$out/lib/${libraryName}/resources/app/resources/linux/code.png"
        cp "$icon_file" "$out/share/pixmaps/${iconName}.png"

        # Dynamically determine size of icon and place in appropriate directory
        size=$(identify -format "%wx%h" "$icon_file")
        mkdir -p "$out/share/icons/hicolor/$size/apps"
        cp "$icon_file" "$out/share/icons/hicolor/$size/apps/${iconName}.png"
      ''
      # Override the previously determined VSCODE_PATH with the one we know to be correct
      + (lib.optionalString patchVSCodePath ''
        sed -i "/ELECTRON=/iVSCODE_PATH='$out/lib/${libraryName}'" "$out/bin/${executableName}"
        grep -q "VSCODE_PATH='$out/lib/${libraryName}'" "$out/bin/${executableName}" # check if sed succeeded
      '')
      # Remove native encryption code, as it derives the key from the executable path which does not work for us.
      # The credentials should be stored in a secure keychain already, so the benefit of this is questionable
      # in the first place.
      # Also remove prebuilt Copilot binaries that seemingly have been added by accident.
      + ''
        rm -rf $out/lib/${libraryName}/resources/app/node_modules/vscode-encrypt
        rm -rf $out/lib/${libraryName}/resources/app/node_modules/@github/copilot-linuxmusl*

        runHook postInstall
      '';

      preFixup = ''
        gappsWrapperArgs+=(
            --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libdbusmenu ]}
          --prefix PATH : ${
            lib.makeBinPath [
              # for moving files to trash
              glib

              # for launcher and bundled helper scripts
              gawk
              grep
              sed
              coreutils
              which

              # provides `getconf` for ps-fallback script that only runs on Linux
              getconf
            ]
          }
          --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true --wayland-text-input-version=3}}"
          --append-flags ${lib.escapeShellArg commandLineArgs}
        )
      ''
      + preFixup;

      # See https://github.com/NixOS/nixpkgs/issues/49643#issuecomment-873853897
      postPatch =
        # disable update checks
        ''
          tmpProductJson="$(mktemp)"
          jq 'del(.updateUrl, .backupUpdateUrl)' resources/app/product.json > "$tmpProductJson"
          mv "$tmpProductJson" resources/app/product.json
        ''
        # this is a fix for "save as root" functionality
        + ''
          packed="resources/app/node_modules.asar"
          unpacked="resources/app/node_modules"
          asar extract "$packed" "$unpacked"
          substituteInPlace $unpacked/@vscode/sudo-prompt/index.js \
            --replace-fail "/usr/bin/pkexec" "/run/wrappers/bin/pkexec" \
            --replace-fail "/bin/bash" "${bash}/bin/bash"
          rm -rf "$packed"
        ''
        # without this symlink loading JsChardet, the library that is used for auto encoding detection when files.autoGuessEncoding is true,
        # fails to load with: electron/js2c/renderer_init: Error: Cannot find module 'jschardet'
        # and the window immediately closes which renders VSCode unusable
        + ''
          ln -rs "$unpacked" "$packed"
        ''
        # Some resources, such as Tree-Sitter WASM, are loaded directly from this directory.
        # Keep it available without duplicating the extracted files.
        + ''
          rm -rf "resources/app/node_modules.asar.unpacked"
          ln -rs "$unpacked" "resources/app/node_modules.asar.unpacked"
        ''
        + (
          let
            nodeModulesPath = "resources/app/node_modules";

            # see https://www.npmjs.com/package/@vscode/ripgrep-universal?activeTab=code
            ripgrepSystem =
              {
                aarch64-linux = "linux-arm64";
                x86_64-linux = "linux-x64";
              }
              .${stdenv.hostPlatform.system}
                or (throw "Unknown system for ripgrep-universal: ${stdenv.hostPlatform.system}");

            resolvedRipgrepPath =
              if ripgrepPath != null then
                ripgrepPath
              else if lib.versionAtLeast vscodeVersion "1.122.0" then
                "@vscode/ripgrep-universal/bin/${ripgrepSystem}/rg"
              else
                "@vscode/ripgrep/bin/rg";

            vscodeRipgrep = "${nodeModulesPath}/${resolvedRipgrepPath}";
          in
          if !useVSCodeRipgrep then
            ''
              rm ${vscodeRipgrep}
              ln -s ${ripgrep}/bin/rg ${vscodeRipgrep}
            ''
          else
            ''
              chmod +x ${vscodeRipgrep}
            ''
        )
        + postPatch;

      postFixup = ''
        patchelf \
          --add-needed ${libglvnd}/lib/libGLESv2.so.2 \
          --add-needed ${libglvnd}/lib/libGL.so.1 \
          --add-needed ${libglvnd}/lib/libEGL.so.1 \
          $out/lib/${libraryName}/${executableName}
      ''
      # restore original vsce-sign, which has integrity checks
      + (lib.optionalString hasVsceSign ''
        cp -r ./resources/app/node_modules/@vscode/vsce-sign/bin/vsce-sign "$out/lib/vscode/resources/app/node_modules/@vscode/vsce-sign/bin/vsce-sign"
        patchelf \
          --add-needed ${lib.getLib openssl}/lib/libssl.so.3 \
          $out/lib/vscode/resources/app/node_modules/@vscode/vsce-sign/bin/vsce-sign
        chmod +x $out/lib/vscode/resources/app/node_modules/@vscode/vsce-sign/bin/vsce-sign
      '')
      + postFixup;

      inherit meta;
    };
}
