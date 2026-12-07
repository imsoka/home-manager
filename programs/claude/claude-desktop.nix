{ pkgs, claude-desktop, ... }:

# Variante normal, no la -fhs: esa solo hace falta para servidores MCP locales.
# Se toma de los packages del flake y no de su overlay porque el paquete es
# unfree y el pkgs de home-manager no lo permite; el flake ya lo autoriza.
{
  home.packages = [ claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop ];
}
