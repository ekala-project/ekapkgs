{
  lib,
  fetchurl,
  makeWrapper,
  symlinkJoin,
  base,
  enableLanguages,
}:

let
  # Each hash is `nix hash file <code>.traineddata` from tessdata 4.1.0.
  hashes = lib.importJSON ./languages.json;
  codes = if enableLanguages == null then builtins.attrNames hashes else enableLanguages;
  models = lib.genAttrs codes (
    code:
    fetchurl {
      url = "https://raw.githubusercontent.com/tesseract-ocr/tessdata/4.1.0/${code}.traineddata";
      hash = hashes.${code} or (throw "Unknown Tesseract language '${code}'");
    }
  );
in
# Reuse the engine when a user changes their selection.
symlinkJoin {
  inherit (base) pname version meta;

  paths = [ base ];

  nativeBuildInputs = [ makeWrapper ];

  postBuild = ''
    mkdir -p "$out/share/tessdata"
    ${lib.concatStringsSep "\n" (
      lib.mapAttrsToList (
        code: model: ''ln -s ${model} "$out/share/tessdata/${code}.traineddata"''
      ) models
    )}
    wrapProgram "$out/bin/tesseract" --set-default TESSDATA_PREFIX "$out/share/tessdata"
  '';
}
