{
  lib,
  stdenv,
  fetchurl,
  buildMozillaMach,
  wrapFirefox,
}:

let
  version = "153.9.0esr";
  firefox-esr-unwrapped = buildMozillaMach {
    pname = "firefox-esr";
    inherit version;
    applicationName = "Firefox ESR";

    src = fetchurl {
      url = "mirror://mozilla/firefox/releases/${version}/source/firefox-${version}.source.tar.xz";
      sha512 = "fbb4216481440e9c3ba390c3ca1522d751dfafade5e7c3befcf61a569fe0c7b7563b65d7cb94d817f88b781bc08d7b891d1ffba6f562beee083897c9c5317a23";
    };

    meta = {
      changelog = "https://www.firefox.com/en-US/firefox/${lib.removeSuffix "esr" version}/releasenotes/";
      description = "Web browser built from Firefox Extended Support Release source tree";
      homepage = "http://www.mozilla.com/en-US/firefox/";
      platforms = lib.platforms.unix;
      broken = stdenv.buildPlatform.is32bit;
      maxSilent = 14400;
      license = lib.licenses.mpl20;
      mainProgram = "firefox";
    };
  };
in
wrapFirefox firefox-esr-unwrapped {
  pname = "firefox-esr";
  nameSuffix = "-esr";
  wmClass = "firefox-esr";
  icon = "firefox-esr";
}
