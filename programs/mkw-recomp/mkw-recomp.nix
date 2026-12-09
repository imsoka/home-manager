{ config, ... }:

# Mario Kart World recompilado (mkw-recomp, AppImage v0.1.24). El juego se
# prepara desde el dump propio en ~/.local/share/mkw-recomp (fuera del repo a
# propósito). El AppImage no corre en NixOS sin nix-ld, así que se lanza
# dentro de steam-run, desde la carpeta extraída (pkg/).
let
  game = "${config.home.homeDirectory}/.local/share/mkw-recomp";
  # Ruta del sistema, no del store: steam-run es el de NixOS
  # El AppRun extraído toma pkg/ como carpeta de datos; MKW_GAME_DIR los deja donde estaban
  launch = "env MKW_GAME_DIR=${game} /run/current-system/sw/bin/steam-run ${game}/pkg/AppRun --play";
in {
  xdg.desktopEntries.mkw-recomp = {
    name = "Mario Kart World (recomp)";
    exec = launch;
    icon = "${game}/pkg/mkw-recomp.png";
    categories = [ "Game" ];
  };

  # Colección "Nativos" de Pegasus (pegasus-library)
  xdg.configFile."pegasus-library/native/mkw-recomp.json".text = builtins.toJSON {
    id = "mkw-recomp";
    title = "Mario Kart World (recomp)";
    inherit launch;
    summary = "Port nativo de Mario Kart World (mkw-recomp v0.1.24). Necesita el juego preparado desde tu dump.";
    developers = [ "Nintendo EPD" ];
    publishers = [ "Nintendo" ];
    release = "2025-06-05";
    # IGDB: portada, key art sin logo y logo en color
    assets = {
      boxFront = "https://images.igdb.com/igdb/image/upload/t_original/cob9s9.jpg";
      background = "https://images.igdb.com/igdb/image/upload/t_original/ar3o77.jpg";
      logo = "https://images.igdb.com/igdb/image/upload/t_original/ar3o7c.png";
    };
  };
}
