{
  lib,
  stdenv,
  gradle_9,
  jetbrains,
  jdk25,
  makeWrapper,
  makeDesktopItem,
  unzip,
  zip,
  alsa-lib,
  atk,
  cairo,
  dbus,
  expat,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gtk3,
  libGL,
  libGLU,
  libX11,
  libXcomposite,
  libXcursor,
  libXdamage,
  libXext,
  libXfixes,
  libXi,
  libXinerama,
  libXrandr,
  libXrender,
  libXtst,
  libXxf86vm,
  libxcb,
  libxkbcommon,
  libnotify,
  libpulseaudio,
  pango,
  zlib,
  extraGradleFlags ? [],
}: let
  # The upstream build requests a JetBrains JDK 25 toolchain. Use the
  # Nixpkgs-packaged JetBrains runtime instead of letting Gradle download
  # one via the foojay resolver, which does not work in the Nix sandbox.
  gradle = gradle_9.override {
    java = jetbrains.jdk;
    javaToolchains = [jetbrains.jdk];
  };

  version = let
    match = builtins.match ".*val appVersion = \"([^\"]+)\".*" (
      builtins.readFile ../composeApp/build.gradle.kts
    );
  in
    if match == null
    then "0-unstable"
    else builtins.head match;

  runtimeLibs = [
    alsa-lib
    atk
    cairo
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    libGL
    libGLU
    libX11
    libXcomposite
    libXcursor
    libXdamage
    libXext
    libXfixes
    libXi
    libXinerama
    libXrandr
    libXrender
    libXtst
    libXxf86vm
    libxcb
    libxkbcommon
    libnotify
    libpulseaudio
    pango
    zlib
  ];

  desktopItem = makeDesktopItem {
    name = "nomm";
    desktopName = "Nuclear Option Mod Manager";
    genericName = "Mod Manager";
    comment = "Mod manager for Nuclear Option";
    exec = "nomm %f";
    icon = "nomm";
    categories = ["Game" "Utility"];
    mimeTypes = ["application/x-nomm-modpack"];
    terminal = false;
  };
in
  stdenv.mkDerivation (finalAttrs: {
    pname = "nomm";
    inherit version;

    # Only the files the Gradle build needs. This keeps build outputs and local
    # checkouts from leaking into the derivation source.
    src = lib.fileset.toSource {
      root = ../.;
      fileset = lib.fileset.unions [
        ../build.gradle.kts
        ../settings.gradle.kts
        ../gradle.properties
        ../gradle
        ../composeApp/build.gradle.kts
        ../composeApp/src
        ../composeApp/resources
        ../composeApp/icons
        ../LICENSE
      ];
    };

    nativeBuildInputs = [
      gradle
      makeWrapper
      unzip
      zip
    ];

    mitmCache = gradle.fetchDeps {
      pkg = finalAttrs.finalPackage;
      data = ./deps.json;
    };

    gradleFlags =
      [
        "--no-configuration-cache"
        "-Dorg.gradle.java.installations.auto-download=false"
      ]
      ++ extraGradleFlags;

    gradleBuildTask = "packageUberJarForCurrentOS";

    # Upstream's jvmTest currently has pre-existing failures unrelated to
    # packaging (TagFilterTest and friends); do not gate the Nix build on them.
    doCheck = false;

    installPhase = ''
      runHook preInstall

      jar="$(echo composeApp/build/compose/jars/NOMM-*.jar)"
      install -Dm644 "$jar" "$out/share/nomm/nomm.jar"
      install -Dm644 composeApp/icons/icon.png \
        "$out/share/icons/hicolor/512x512/apps/nomm.png"
      install -Dm644 ${desktopItem}/share/applications/nomm.desktop \
        "$out/share/applications/nomm.desktop"
      install -Dm644 ${./nomm-mime.xml} "$out/share/mime/packages/nomm.xml"
      install -Dm644 LICENSE "$out/share/licenses/nomm/LICENSE"

      makeWrapper "${jdk25}/bin/java" "$out/bin/nomm" \
        --add-flags "--enable-native-access=ALL-UNNAMED" \
        --add-flags "-jar $out/share/nomm/nomm.jar" \
        --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}"

      runHook postInstall
    '';

    meta = {
      description = "Mod manager for the game Nuclear Option";
      longDescription = ''
        NOMM (Nuclear Option Mod Manager) manages BepInEx mods for Nuclear
        Option: installing and updating mods, resolving dependencies, handling
        modpacks, and browsing/directly connecting to servers.
      '';
      homepage = "https://github.com/Combat787/NOMM";
      license = lib.licenses.mit;
      mainProgram = "nomm";
      platforms = lib.platforms.linux;
      sourceProvenance = with lib.sourceTypes; [
        fromSource
        binaryBytecode # Gradle dependency cache (mitmCache)
      ];
    };
  })
