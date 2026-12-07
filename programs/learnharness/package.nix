# LearnHarness empaquetado como en nixpkgs (appimageTools.wrapType2), salvo que la
# versión y el hash no se escriben aquí: salen del `latest-linux.yml` de la última
# release (input `learnharness-release` del flake), así que `nix flake update`
# también actualiza la app sin guardar ningún hash a mano.
{
  lib,
  appimageTools,
  fetchurl,
  learnharnessRelease,
}:

let
  # latest-linux.yml es el feed de autoactualización de electron-builder:
  #   version: 0.8.0
  #   files:
  #     - url: LearnHarness-0.8.0-x86_64.AppImage
  #       sha512: <base64>
  #     - url: LearnHarness-0.8.0-amd64.deb   (el orden no es fijo)
  #       sha512: <base64>
  lines = lib.splitString "\n" (builtins.readFile learnharnessRelease);
  value =
    key: line:
    let
      m = builtins.match "[ -]*${key}: *'?([^']*)'? *" line;
    in
    if m == null then null else lib.head m;
  firstValue =
    key: ls:
    lib.findFirst (v: v != null) (throw "learnharness: latest-linux.yml sin `${key}`") (
      map (value key) ls
    );
  appImageAt = lib.lists.findFirstIndex (
    l: lib.hasSuffix "-x86_64.AppImage" (toString (value "url" l))
  ) (throw "learnharness: latest-linux.yml sin AppImage x86_64") lines;
  appImage = value "url" (lib.elemAt lines appImageAt);
  afterAppImage = lib.drop (appImageAt + 1) lines;

  pname = "learnharness";
  version = firstValue "version" lines;

  src = fetchurl {
    url = "https://github.com/amosblomqvist/learnharness/releases/download/v${version}/${appImage}";
    hash = "sha512-${firstValue "sha512" afterAppImage}";
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  # Lanzador e icono del propio AppImage, con Exec apuntando al binario envuelto
  extraInstallCommands =
    let
      contents = appimageTools.extract { inherit pname version src; };
    in
    ''
      install -Dm444 ${contents}/learnharness.desktop -t $out/share/applications
      substituteInPlace $out/share/applications/learnharness.desktop \
        --replace-fail 'Exec=AppRun --no-sandbox' 'Exec=${pname}'
      cp -r ${contents}/usr/share/icons $out/share
    '';

  # El idioma del dictado (Deepgram) se elige en la app: Ajustes → Providers →
  # Dictation → Language (desde 0.4.0; antes había que parchear el bundle).

  meta = {
    description = "Agent harness for learning: adaptive teaching, practice and a persistent knowledge graph";
    homepage = "https://github.com/amosblomqvist/learnharness";
    license = lib.licenses.agpl3Only;
    mainProgram = "learnharness";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
