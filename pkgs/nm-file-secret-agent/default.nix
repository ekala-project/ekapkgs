{
  lib,
  fetchFromCodeberg,
  rustPlatform,
  dbus,
  networkmanager,
  pkg-config,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nm-file-secret-agent";
  version = "1.2.0";

  src = fetchFromCodeberg {
    owner = "lilly";
    repo = "nm-file-secret-agent";
    rev = "v${finalAttrs.version}";
    hash = "sha256-exU+9fN2Wt2+0lQoZS4TFPhCcoDPWEIZldRO9LKux3U=";
  };

  cargoHash = "sha256-jxeEubl1uXmnapvP2OV4jCQWoavAVPbSPL1C3fFtJlE=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ dbus ];

  meta = {
    description = "NetworkManager secret agent that responds with the content of preconfigured files";
    mainProgram = "nm-file-secret-agent";
    homepage = "https://codeberg.org/lilly/nm-file-secret-agent";
    license = lib.licenses.mit;
    platforms = lib.lists.intersectLists dbus.meta.platforms networkmanager.meta.platforms;
  };
})
