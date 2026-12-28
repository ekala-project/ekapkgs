{ runCommand, tesseract }:

let
  selected = tesseract.override {
    enableLanguages = [
      "eng"
      "osd"
    ];
  };
in
runCommand "tesseract-test-languages" { } ''
  unset TESSDATA_PREFIX
  diff -u <(printf 'eng\nosd\n') <(${selected}/bin/tesseract --list-langs | tail -n +2 | sort)

  # Listing checks filenames only. Load each model on a blank image.
  { printf 'P5\n64 64\n255\n'; head -c 4096 /dev/zero; } > blank.pgm
  for lang in eng osd; do
    ${selected}/bin/tesseract blank.pgm stdout -l "$lang" --psm 6
    test ! -e "${tesseract}/share/tessdata/$lang.traineddata"
  done

  mkdir custom
  ln -s ${selected}/share/tessdata/eng.traineddata custom/
  TESSDATA_PREFIX="$PWD/custom" ${selected}/bin/tesseract --list-langs | tail -n +2 > actual
  diff -u <(echo eng) actual
  touch "$out"
''
