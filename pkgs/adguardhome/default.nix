{
  lib,
  fetchFromGitHub,
  buildGoModule,
  buildNpmPackage,
}:

buildGoModule (finalAttrs: {
  pname = "adguardhome";
  version = "0.107.78";

  src = fetchFromGitHub {
    owner = "AdguardTeam";
    repo = "AdGuardHome";
    tag = "v${finalAttrs.version}";
    hash = "sha256-u/fAvBgaoGph+BeTO/QzFtuFvJnnwaJRK3qmRhubj5w=";
  };

  vendorHash = "sha256-+LqNok2kaHQnVJA5cVX1MB31uLFfNxb952lzZk8V8Z8=";

  dashboard = buildNpmPackage {
    inherit (finalAttrs) src version;
    pname = "adguardhome-dashboard";
    # ms-2.0.0 is locked with both a sha1 and a sha512 integrity; the npm
    # cache only stores the sha512 entry, so `npm ci --offline` fails with
    # ENOTCACHED for the sha1 one. Normalize to the sha512 integrity.
    postPatch = ''
      cd client
      substituteInPlace package-lock.json --replace-fail \
        '"integrity": "sha1-VgiurfwAvmwpAd9fmGF4jeDVl8g="' \
        '"integrity": "sha512-Tpp60P6IUJDTuOq/5Z8cdskzJujfwqfOTkrwIwj7IRISpnkJnT6SyJ4PCPnGMoFjC9ddhal5KVIYtAt97ix05A=="'
    '';
    npmDepsHash = "sha256-PiOWo8mrTwVfSUbtFIoaHaZoSlZkqZTdldHXTDRTge0=";
    npmBuildScript = "build-prod";
    postBuild = ''
      mkdir -p $out/build/
      cp -r ../build/static/ $out/build/
    '';
  };

  preBuild = ''
    cp -r ${finalAttrs.dashboard}/build/static build
  '';

  ldflags = [
    "-s"
    "-w"
    "-X github.com/AdguardTeam/AdGuardHome/internal/version.version=${finalAttrs.version}"
  ];

  meta = {
    homepage = "https://github.com/AdguardTeam/AdGuardHome";
    description = "Network-wide ads & trackers blocking DNS server";
    license = lib.licenses.gpl3Only;
    mainProgram = "AdGuardHome";
  };
})
