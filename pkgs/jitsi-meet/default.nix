{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  libarchive,
  nodejs,
  prefetch-npm-deps,
}:

let
  version = "1.0.9365";
in
buildNpmPackage {
  pname = "jitsi-meet";
  inherit version;

  src = fetchFromGitHub {
    owner = "jitsi";
    repo = "jitsi-meet";
    tag = lib.last (lib.splitVersion version);
    hash = "sha256-gAXY40jvQjGhitbpWjJ+C8GZwuRu/zyJw2NN5yf/l6o=";
  };

  npmDepsHash = "sha256-5fGaX8VFCCMkTeQuhFPwd9W7cBNVML/bVYLODq07s5w=";

  makeCacheWritable = true;

  env.forceGitDeps = true;

  nativeBuildInputs = [
    libarchive
    prefetch-npm-deps
  ];

  buildPhase = ''
    runHook preBuild

    # buildNpmPackage only installs node_modules in its default buildPhase,
    # so a custom buildPhase has to run `npm ci` itself. Scripts are skipped
    # since git dependency prepare steps try to hit the network; of the
    # postinstall script only patch-package matters for the web build.
    # The lockfile mixes sha1 and sha512 integrities for the same tarballs
    # while the npm cache only stores one, so rewrite them to match the cache.
    export CACHE_MAP_PATH="$TMPDIR/cache-map"
    npmDeps="$npm_config_cache" prefetch-npm-deps --map-cache
    npmDeps="$npm_config_cache" prefetch-npm-deps --fixup-lockfile package-lock.json
    # The git dependencies are react-native (mobile only) modules whose
    # "prepare" would run a networked `npm install`; tell pacote to skip it.
    export _PACOTE_NO_PREPARE_=$(node -e '
      const lock = require("./package-lock.json");
      console.log(Object.values(lock.packages)
        .map((p) => p.resolved)
        .filter((r) => r && r.startsWith("git+"))
        .join("\n"));
    ')
    npm ci --offline --ignore-scripts --cache=$npm_config_cache
    patchShebangs node_modules
    ./node_modules/.bin/patch-package --error-on-fail

    make source-package
    runHook postBuild
  '';

  # yes, the only way in the build system is to generate a tarball and extract
  # it immediately after
  installPhase = ''
    runHook preInstall
    mkdir -p $out
    bsdtar -xf jitsi-meet.tar.bz2 -C $out --strip-components 1
    runHook postInstall
  '';

  dontNpmInstall = true;

  # The repo also tags every CI build (jitsi-meet_N, bare N) and the mobile
  # apps/SDKs (mobile-app-x.y.z, ...); only stable/jitsi-meet_N are releases.
  passthru.ekapkgs-update.version-regex = "^stable/jitsi-meet_([0-9]+)$";

  meta = {
    description = "Secure, Simple and Scalable Video Conferences";
    longDescription = ''
      Jitsi Meet is an open-source (Apache) WebRTC JavaScript application that uses Jitsi Videobridge
      to provide high quality, secure and scalable video conferences.
    '';
    homepage = "https://github.com/jitsi/jitsi-meet";
    license = lib.licenses.asl20;
    inherit (nodejs.meta) platforms;
  };
}
