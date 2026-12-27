{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  fetchurl,
  linkFarm,
  dotnet-sdk,
  patchelf,
  versionCheckHook,
  gettext,
  intltool,
  makeWrapper,
  gtk4,
  glib,
  libadwaita,
  cairo,
  pango,
  gdk-pixbuf,
  librsvg,
  webp-pixbuf-loader,
  gsettings-desktop-schemas,
  adwaita-icon-theme,
}:

let
  # Restore only the dependencies of the application, without the benchmark
  # and test projects. Each package is a separate fixed-output download.
  nuget = linkFarm "pinta-nuget" (
    map (
      dep:
      let
        id = lib.toLower dep.pname;
        name = "${id}.${dep.version}.nupkg";
      in
      {
        inherit name;
        path = fetchurl {
          url = "https://api.nuget.org/v3-flatcontainer/${id}/${dep.version}/${name}";
          inherit (dep) hash;
        };
      }
    ) (lib.importJSON ./deps.json)
  );
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "pinta";
  version = "3.1.2";

  src = fetchFromGitHub {
    owner = "PintaProject";
    repo = "Pinta";
    tag = finalAttrs.version;
    hash = "sha256-CTASSNMZneU0PQKsDZ/ZMwTkXdJNlVCafaDFqzmh2CM=";
  };

  nativeBuildInputs = [
    dotnet-sdk
    patchelf
    gettext
    intltool
    makeWrapper
  ];

  strictDeps = true;

  env = {
    TargetFramework = "net10.0";
    DOTNET_CLI_TELEMETRY_OPTOUT = "1";
    DOTNET_NOLOGO = "1";
  };

  configurePhase = ''
    runHook preConfigure
    export HOME="$TMPDIR"
    dotnet restore Pinta --source ${nuget} -p:NuGetAudit=false -p:UseAppHost=false
    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild
    dotnet publish Pinta --no-restore -c Release -o "$PWD/publish" \
      -p:BuildTranslations=true -p:UseAppHost=false -p:UseSharedCompilation=false
    intltool-merge -x po xdg/com.github.PintaProject.Pinta.metainfo.xml{.in,}
    intltool-merge -d po xdg/com.github.PintaProject.Pinta.desktop{.in,}
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    dotnet msbuild installer/linux/install.proj -target:Install \
      -p:SourceDir="$PWD" -p:PublishDir="$PWD/publish" -p:InstallPrefix="$out"

    # The SDK supplies .NET 10, while the standalone runtime still targets
    # .NET 9. Install only the matching runtime, without the build tools.
    runtime="$out/lib/dotnet"
    mkdir -p "$runtime/shared"
    cp -r ${dotnet-sdk}/share/dotnet/{dotnet,host,LICENSE.txt,ThirdPartyNotices.txt} "$runtime/"
    cp -r ${dotnet-sdk}/share/dotnet/shared/Microsoft.NETCore.App "$runtime/shared/"

    # Keep the debugger library linked to the copied runtime instead of
    # retaining the entire SDK and its download in the application closure.
    for so in "$runtime"/shared/Microsoft.NETCore.App/*/libmscordbi.so; do
      chmod u+w "$so"
      rpath=$(patchelf --print-rpath "$so" | sed "s|${dotnet-sdk}/share/dotnet|$runtime|g")
      patchelf --set-rpath "$rpath" "$so"
    done

    cat ${librsvg}/${gdk-pixbuf.binaryDir}/loaders.cache \
      ${webp-pixbuf-loader}/${gdk-pixbuf.binaryDir}/webp-loaders.cache > "$out/lib/loaders.cache"
    makeWrapper "$runtime/dotnet" "$out/bin/pinta" \
      --add-flags "$out/lib/pinta/Pinta.dll" \
      --set GDK_PIXBUF_MODULE_FILE "$out/lib/loaders.cache" \
      --prefix XDG_DATA_DIRS : "$out/share:${adwaita-icon-theme}/share:${gsettings-desktop-schemas}/share/gsettings-schemas/${gsettings-desktop-schemas.name}" \
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          gtk4
          glib
          libadwaita
          pango
          cairo
          gdk-pixbuf
        ]
      }"
    runHook postInstall
  '';

  disallowedReferences = [ dotnet-sdk ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";

  meta = {
    description = "Drawing and image editing application modeled after Paint.NET";
    homepage = "https://www.pinta-project.com/";
    changelog = "https://github.com/PintaProject/Pinta/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "pinta";
  };
})
