{ pkgs, claude-desktop, ... }:

# Variante normal, no la -fhs: esa solo hace falta para servidores MCP locales.
# Se toma de los packages del flake y no de su overlay porque el paquete es
# unfree y el pkgs de home-manager no lo permite; el flake ya lo autoriza.
let
  base = claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop;
  schemas = p: "${p}/share/gsettings-schemas/${p.name}";
  # El paquete no usa wrapGAppsHook: sin el esquema org.gtk.Settings.FileChooser
  # el selector de carpetas de GTK aborta la app al abrirse.
  # Sin XDG_CURRENT_DESKTOP (niri) Chromium no detecta gnome-keyring y guarda
  # la sesión en texto plano sin persistirla: pide autorizar en cada arranque.
  wrapped = pkgs.symlinkJoin {
    name = "claude-desktop";
    paths = [ base ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/claude-desktop \
        --prefix XDG_DATA_DIRS : ${schemas pkgs.gtk3}:${schemas pkgs.gsettings-desktop-schemas} \
        --add-flags --password-store=gnome-libsecret
    '';
  };
in
{
  home.packages = [ wrapped ];
}
