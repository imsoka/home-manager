{ pkgs, config, ... }:

let
  setDefaultCompatTool = pkgs.writers.writePython3Bin "set-default-compat-tool" {
    libraries = [ pkgs.python3Packages.vdf ];
  } (builtins.readFile ./set-default-compat-tool.py);

  setLaunchOptions = pkgs.writers.writePython3Bin "set-launch-options" {
    libraries = [ pkgs.python3Packages.vdf ];
  } (builtins.readFile ./set-launch-options.py);

  # Va antes que el steam del sistema en el PATH, así que lo usan el .desktop
  # y los lanzadores
  steamWrapper = pkgs.writeShellApplication {
    name = "steam";
    runtimeInputs = with pkgs; [
      curl jq coreutils gnutar gzip findutils procps libnotify util-linux zenity
      setDefaultCompatTool setLaunchOptions
    ];
    # Ruta estable del perfil: queda escrita en las opciones de lanzamiento
    # y no debe cambiar con cada generación
    text = ''
      steam_gamescope=${config.home.profileDirectory}/bin/steam-gamescope
      # Comandos delante de las opciones de lanzamiento de juegos concretos,
      # como "<appid>=<comando>" (ver set-launch-options.py)
      game_prefixes=()
    '' + builtins.readFile ./steam-proton-ge.sh;
  };

  steamGamescope = pkgs.writeShellApplication {
    name = "steam-gamescope";
    text = builtins.readFile ./steam-gamescope.sh;
  };

  steamGameWorkspace = pkgs.writeShellApplication {
    name = "steam-game-workspace";
    runtimeInputs = with pkgs; [ niri jq xdotool xprop gnugrep coreutils ];
    text = builtins.readFile ./steam-game-workspace.sh;
  };
in {
  home.packages = [ steamWrapper steamGamescope ];

  systemd.user.services.steam-game-workspace = {
    Unit = {
      Description = "Mueve Steam y sus juegos a workspaces \"steam\" y \"game\" temporales";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${steamGameWorkspace}/bin/steam-game-workspace";
      Restart = "on-failure";
      RestartSec = 2;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # Project Zomboid (GLFW) solo acepta mandos con mapeo exacto por GUID, y el
  # Xbox virtual de Moonshine lleva versión 0x0100, que su gamecontrollerdb no
  # tiene. Esta ruta la lee además de la suya. Mapeo del Xbox One de Linux:
  # mismos botones y ejes que el mando virtual.
  home.file."Zomboid/joypads/gamecontrollerdb.txt".text = ''
    030000005e040000dd02000000010000,Moonshine Xbox One,a:b0,b:b1,back:b6,dpdown:h0.4,dpleft:h0.8,dpright:h0.2,dpup:h0.1,guide:b8,leftshoulder:b4,leftstick:b9,lefttrigger:a2,leftx:a0,lefty:a1,rightshoulder:b5,rightstick:b10,righttrigger:a5,rightx:a3,righty:a4,start:b7,x:b2,y:b3,platform:Linux,
  '';
}
