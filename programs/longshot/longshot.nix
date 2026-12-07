{ ... }:

# Longshot: Ocarina of Time (Switch 2) recompilado de forma nativa. /games/Longshot
# es su carpeta de versión (builder oficial, builds/, profile/); el comando
# `longshot` (sistema) arranca el builder, que compila si hace falta y lanza el juego.
let
  launch = "/run/current-system/sw/bin/longshot";
in {
  xdg.desktopEntries.longshot = {
    name = "The Legend of Zelda: Ocarina of Time (Longshot)";
    exec = launch;
    icon = "/games/Longshot/builds/default/data/longshot.png";
    categories = [ "Game" ];
  };

  # Colección "Nativos" de Pegasus (pegasus-library)
  xdg.configFile."pegasus-library/native/longshot.json".text = builtins.toJSON {
    id = "longshot";
    title = "The Legend of Zelda: Ocarina of Time (Longshot)";
    # Por XWayland: ferriscope (Moonshine) deja delante la primera ventana
    # Wayland nativa, que es Pegasus, y el juego quedaría oculto detrás.
    # Audio por Pulse: SDL3 iría a PipeWire directo y se saltaría el
    # PULSE_SERVER de Moonshine, y el sonido saldría por el PC
    launch = "/run/current-system/sw/bin/env SDL_VIDEO_DRIVER=x11 SDL_AUDIO_DRIVER=pulseaudio ${launch}";
    developers = [ "Nintendo EPD" ];
    publishers = [ "Nintendo" ];
    release = "2026-11-05";
    summary = "Ocarina of Time de Switch 2 recompilado de forma nativa con Longshot, desde tu propia copia.";
    # IGDB: portada, key art sin logo y logo en color
    assets = {
      boxFront = "https://images.igdb.com/igdb/image/upload/t_original/cocv5r.jpg";
      background = "https://images.igdb.com/igdb/image/upload/t_original/ar6zbx.jpg";
      logo = "https://images.igdb.com/igdb/image/upload/t_original/ar627t.png";
    };
  };
}
