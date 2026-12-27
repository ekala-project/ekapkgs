{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeBinaryWrapper,
}:

let
  repo = "ori-releases";

  platformMap = {
    x86_64-linux = "linux-x64";
    aarch64-linux = "linux-arm64";
    aarch64-darwin = "darwin-arm64";
  };

  system = stdenv.hostPlatform.system;
  platform = platformMap.${system} or (throw "ori: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-vVrbwaMzTvfZWaXqMidA7+lZiIR8bxJpxIEb9DXg7uU=";
    aarch64-linux = "sha256-KPT48NNsKJUxd/h+WaQr003qyfb+eZAu7fchkyA+ui4=";
    aarch64-darwin = "sha256-EKMWZZMM5HCcIP97UgCaWj8BZGD6vaI5/zMbEeAXTOg=";
  };
in
stdenv.mkDerivation (
  finalAttrs:
  let
    tag = "cli-${finalAttrs.version}-7dddde5b";
  in
  {
    pname = "ori";
    version = "0.20.5";

    src = fetchurl {
      url = "https://github.com/OpenRouterLabs/${repo}/releases/download/${tag}/ori-${platform}";
      hash = hashes.${system};
    };

    dontUnpack = true;

    # bun-compiled binary: stripping corrupts the embedded bytecode.
    dontStrip = true;

    nativeBuildInputs = [
      makeBinaryWrapper
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

    installPhase = ''
      runHook preInstall

      install -Dm755 $src $out/bin/ori
      wrapProgram $out/bin/ori --set-default ORI_TELEMETRY 0

      runHook postInstall
    '';

    # The CLI separates the version and build hash with a plus sign.
    doInstallCheck = true;

    installCheckPhase = ''
      runHook preInstallCheck

      HOME=$(mktemp -d) $out/bin/ori --version | grep -F "${
        lib.replaceStrings [ "-" ] [ "+" ] (lib.removePrefix "cli-" tag)
      }"

      runHook postInstallCheck
    '';

    # Compare only the release version. The updater rewrites tag with the full
    # upstream ref, including its commit hash. Hex digits like "b2" can look
    # like a beta suffix, so let the exact stable tag pattern select releases.
    passthru.ekapkgs-update = {
      version-regex = "^cli-([0-9]+[.][0-9]+[.][0-9]+)-[0-9a-f]{7,40}$";
      include-prereleases = true;
    };

    meta = {
      description = "OpenRouter CLI for managing agent environments across coding tools";
      homepage = "https://openrouter.ai/labs/ori";
      changelog = "https://github.com/OpenRouterLabs/${repo}/releases/tag/${tag}";
      license = lib.licenses.unfree;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      platforms = builtins.attrNames hashes;
      mainProgram = "ori";
    };
  }
)
