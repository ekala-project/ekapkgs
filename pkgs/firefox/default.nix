{
  lib,
  stdenv,
  fetchurl,
  buildMozillaMach,
  wrapFirefox,
}:

let
  version = "161.0";
  firefox-unwrapped = buildMozillaMach {
    pname = "firefox";
    inherit version;

    src = fetchurl {
      url = "mirror://mozilla/firefox/releases/${version}/source/firefox-${version}.source.tar.xz";
      sha512 = "d456b1cb9d514f5be90ec9b4104dc5545dfc3a4a8626e2d862fdc60b6e8c769abfb37045ffc7abd1f8afcdef4eecba67f7ab367d8496fbae374626abd756631d";
    };

    meta = {
      changelog = "https://www.firefox.com/en-US/firefox/${version}/releasenotes/";
      description = "Web browser built from Firefox source tree";
      homepage = "http://www.mozilla.com/en-US/firefox/";
      platforms = lib.platforms.unix;
      broken = stdenv.buildPlatform.is32bit;
      maxSilent = 14400;
      license = lib.licenses.mpl20;
      mainProgram = "firefox";
    };
  };
in
wrapFirefox firefox-unwrapped { }
