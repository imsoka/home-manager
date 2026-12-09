{ config, ... }:

# Dusklight (port nativo de Twilight Princess de GameCube, AppImage v2.0.3 de
# github.com/TwilitRealm/dusklight). El AppImage está extraído en
# ~/.local/share/dusklight/pkg (fuera del repo a propósito) y se lanza dentro
# de steam-run, igual que mkw-recomp. La imagen del disco (GZ2E01/GZ2P01) se
# elige desde la propia app; partidas y ajustes en ~/.local/share/TwilitRealm.
let
  pkg = "${config.home.homeDirectory}/.local/share/dusklight/pkg";
  # Ruta del sistema, no del store: steam-run es el de NixOS
  launch = "/run/current-system/sw/bin/steam-run ${pkg}/AppRun";
in {
  xdg.desktopEntries.dusklight = {
    name = "Dusklight";
    exec = launch;
    icon = "${pkg}/dev.twilitrealm.dusk.png";
    categories = [ "Game" ];
  };

  # Colección "Nativos" de Pegasus (pegasus-library)
  xdg.configFile."pegasus-library/native/dusklight.json".text = builtins.toJSON {
    id = "dusklight";
    title = "The Legend of Zelda: Twilight Princess";
    inherit launch;
    summary = "Dusklight, el port nativo de Twilight Princess (v2.0.3). Necesita tu imagen del disco de GameCube.";
    developers = [ "Nintendo EAD" ];
    publishers = [ "Nintendo" ];
    release = "2006-11-19";
    assets.boxFront = "${pkg}/dev.twilitrealm.dusk.png";
  };
}
