{
  lib,
  buildGoModule,
  fetchFromGitHub,
  pkg-config,
  rustPlatform,
}:

let
  libflux_version = "0.200.0";

  flux = rustPlatform.buildRustPackage (finalAttrs: {
    pname = "libflux";
    version = libflux_version;

    src = fetchFromGitHub {
      owner = "influxdata";
      repo = "flux";
      tag = "v${libflux_version}";
      hash = "sha256-naQKGSYt+zI8N8ydFo0PBNUFnlkieW0Drz/VVeHlL0Q=";
    };

    postPatch = ''
      substituteInPlace flux-core/src/lib.rs \
        --replace-fail "deny(warnings, missing_docs))]" "deny(warnings), allow(dead_code, mismatched_lifetime_syntaxes, unused_assignments))]"
    '';

    sourceRoot = "${finalAttrs.src.name}/libflux";

    cargoHash = "sha256-E5A8PMblOIvZBWKcA+LkRmlSp8JR0pZy0bYMj7hftTg=";

    nativeBuildInputs = [ rustPlatform.bindgenHook ];

    pkgcfg = ''
      Name: flux
      Version: ${libflux_version}
      Description: Library for the InfluxData Flux engine
      Cflags: -I/out/include
      Libs: -L/out/lib -lflux -lpthread
    '';

    postInstall = ''
      mkdir -p $out/include $out/pkgconfig
      cp -r $NIX_BUILD_TOP/${finalAttrs.src.name}/libflux/include/influxdata $out/include
      printf "%s" "$pkgcfg" > $out/pkgconfig/flux.pc
      substituteInPlace $out/pkgconfig/flux.pc \
        --replace-fail /out $out
    '';
  });
in
buildGoModule (finalAttrs: {
  pname = "influxdb";
  version = "1.13.2";

  src = fetchFromGitHub {
    owner = "influxdata";
    repo = "influxdb";
    tag = "v${finalAttrs.version}";
    hash = "sha256-RphVmI1bS5QSA+pgPanjoCS1/VpGJG1MpsPq1eh9Bb4=";
  };

  vendorHash = "sha256-a+yrF1dqMZAqRNq1Moj+zz9kIMPIHr2i4pgWnsbmwMw=";

  nativeBuildInputs = [ pkg-config ];

  env.PKG_CONFIG_PATH = "${flux}/pkgconfig";

  preBuild = ''
    flux_ver=$(grep github.com/influxdata/flux go.mod | awk '{print $2}')
    if [ "$flux_ver" != "v${libflux_version}" ]; then
      echo "go.mod wants libflux $flux_ver, but nix derivation provides ${libflux_version}"
      exit 1
    fi
  '';

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  excludedPackages = "test";

  # 2.x and 3.x are separate product lines (3.x is a Rust rewrite); track 1.x only
  passthru.ekapkgs-update.version-regex = "^v(1\\.[0-9]+\\.[0-9]+)$";

  meta = {
    description = "Open-source distributed time series database";
    license = lib.licenses.mit;
    homepage = "https://influxdata.com/";
    platforms = lib.platforms.unix;
  };
})
