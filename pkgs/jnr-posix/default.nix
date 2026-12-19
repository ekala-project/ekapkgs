{
  stdenv,
  lib,
  fetchFromGitHub,
  java,
  maven,
  which,
  writeText,
}:
let
  pname = "jnr-posix";
  version = "3.2.9";

  src = fetchFromGitHub {
    owner = "jnr";
    repo = "jnr-posix";
    rev = "jnr-posix-${version}";
    hash = "sha256-H4p9V/B/iMN/klgA7V6ALG3vrPtU02shmWve3feG1fw=";
  };

  # SunMiscSignal.java must be compiled with a JDK 8 toolchain (sun.misc isn't
  # reachable with --release 8 on newer JDKs)
  toolchains = writeText "toolchains.xml" ''
    <toolchains>
      <toolchain>
        <type>jdk</type>
        <provides><version>8</version></provides>
        <configuration><jdkHome>${java.v8}</jdkHome></configuration>
      </toolchain>
    </toolchains>
  '';

  deps = stdenv.mkDerivation {
    pname = "deps-${pname}";
    inherit src version;

    nativeBuildInputs = [
      java
      maven
    ];

    buildPhase = ''
      runHook preBuild

      mvn package -t ${toolchains} -Dmaven.test.skip=true -Dmaven.javadoc.skip=true -Dmaven.repo.local=$out/.m2 -Dmaven.wagon.rto=5000

      runHook postBuild
    '';

    # keep only *.{pom,jar,sha1,nbm} and delete all ephemeral files with lastModified timestamps inside
    installPhase = ''
      runHook preInstall

      find $out/.m2 -type f -regex '.+\(\.lastUpdated\|resolver-status\.properties\|_remote\.repositories\)' -delete
      find $out/.m2 -type f -iname '*.pom' -exec sed -i -e 's/\r\+$//' {} \;

      runHook postInstall
    '';

    outputHashMode = "recursive";

    outputHash = "sha256-Xa+hRgnz53CFxaRwlwBa50pq+NR9bmVOAoekh80jjxc=";
  };
in
stdenv.mkDerivation rec {
  inherit version pname src;

  nativeBuildInputs = [
    maven
    which
  ];

  postPatch = ''
    sed -i "s/\/usr\/bin\/id/$(which id | sed 's#/#\\/#g')/g" src/main/java/jnr/posix/JavaPOSIX.java
  '';

  buildPhase = ''
    runHook preBuild

    mvn package --offline -t ${toolchains} -Dmaven.test.skip=true -Dmaven.javadoc.skip=true -Dmaven.repo.local=$(cp -dpR ${deps}/.m2 ./ && chmod +w -R .m2 && pwd)/.m2

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -D target/jnr-posix-${version}.jar $out/share/java/jnr-posix-${version}.jar

    runHook postInstall
  '';

  meta = {
    description = "Lightweight cross-platform POSIX emulation layer for Java, written in Java and is part of the JNR project";
    homepage = "https://github.com/jnr/jnr-posix";
    license = with lib.licenses; [
      epl20
      gpl2Only
      lgpl21Only
    ];
    platforms = lib.platforms.unix;
  };
}
